import test, { after, before, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { Timestamp } from "firebase-admin/firestore";
import {
  db,
  clearAll,
  createUserAndToken,
  callFunction,
  resultOf,
  errorOf,
  waitForFunctions,
  getData,
  listIds,
} from "./helpers.mjs";

const SPACE_ID = "space-a";
const ADMIN_UID = "u-admin";
const ADMIN_EMAIL = "sara.admin@example.test";

before(async () => {
  await clearAll();
  const token = await createUserAndToken({
    uid: "u-warmup",
    email: "warmup@example.test",
  });
  await waitForFunctions(token);
});

beforeEach(async () => {
  await clearAll();
});

after(() => {
  // Admin app has no open handles that need closing for node:test.
});

function assertHttpsError(response, expectedStatus) {
  const error = errorOf(response);
  assert.ok(error, `Expected an error, got: ${JSON.stringify(response.body)}`);
  assert.equal(error.status, expectedStatus, JSON.stringify(response.body));
  assert.equal(typeof error.message, "string");
}

async function seedSpaceAndAdmin() {
  const now = Timestamp.now();
  await db.doc(`spaces/${SPACE_ID}`).set({
    name: "Family A",
    createdByUid: ADMIN_UID,
    createdAt: now,
    updatedAt: now,
  });
  await db.doc(`spaces/${SPACE_ID}/members/${ADMIN_UID}`).set({
    role: "admin",
    status: "active",
    displayName: "Sara Admin",
    joinedAt: now,
  });
  return createUserAndToken({ uid: ADMIN_UID, email: ADMIN_EMAIL });
}

async function seedMember({ uid, email, role, status = "active", spaceId = SPACE_ID }) {
  const token = await createUserAndToken({ uid, email });
  await db.doc(`spaces/${spaceId}/members/${uid}`).set({
    role,
    status,
    displayName: `Fictional ${uid}`,
    joinedAt: Timestamp.now(),
  });
  return token;
}

async function snapshotCounts() {
  const [invitations, secrets, audit] = await Promise.all([
    listIds(`spaces/${SPACE_ID}/invitations`),
    listIds("invitationSecrets"),
    listIds(`spaces/${SPACE_ID}/audit`),
  ]);
  return {
    invitations: invitations.length,
    secrets: secrets.length,
    audit: audit.length,
  };
}

test("unauthenticated call is refused and writes nothing", async () => {
  await seedSpaceAndAdmin();
  const response = await callFunction("createInvitation", {
    spaceId: SPACE_ID,
    email: "new.member@example.test",
    role: "caregiver",
  });
  assertHttpsError(response, "UNAUTHENTICATED");
  assert.deepEqual(await snapshotCounts(), {
    invitations: 0,
    secrets: 0,
    audit: 0,
  });
});

test("only active admins of the target space may create invitations", async () => {
  await seedSpaceAndAdmin();

  const otherAdminToken = await seedMember({
    uid: "u-other-admin",
    email: "other.admin@example.test",
    role: "admin",
    spaceId: "space-b",
  });
  await db.doc("spaces/space-b").set({
    name: "Family B",
    createdByUid: "u-other-admin",
    createdAt: Timestamp.now(),
    updatedAt: Timestamp.now(),
  });

  const tokens = [
    await seedMember({
      uid: "u-caregiver",
      email: "caregiver@example.test",
      role: "caregiver",
    }),
    await seedMember({
      uid: "u-recipient",
      email: "recipient@example.test",
      role: "care_recipient",
    }),
    await seedMember({
      uid: "u-suspended",
      email: "suspended@example.test",
      role: "admin",
      status: "suspended",
    }),
    await seedMember({
      uid: "u-removed",
      email: "removed@example.test",
      role: "admin",
      status: "removed",
    }),
    otherAdminToken,
  ];

  for (const token of tokens) {
    const response = await callFunction(
      "createInvitation",
      { spaceId: SPACE_ID, email: "new.member@example.test", role: "caregiver" },
      token,
    );
    assertHttpsError(response, "PERMISSION_DENIED");
  }

  assert.deepEqual(await snapshotCounts(), {
    invitations: 0,
    secrets: 0,
    audit: 0,
  });
});

test("input validation rejects invalid payloads and writes nothing", async () => {
  const adminToken = await seedSpaceAndAdmin();
  const validEmail = "new.member@example.test";

  const invalidPayloads = [
    null,
    [],
    "not-an-object",
    {},
    { spaceId: "", email: validEmail, role: "caregiver" },
    { spaceId: "space/a", email: validEmail, role: "caregiver" },
    { spaceId: "space a", email: validEmail, role: "caregiver" },
    { spaceId: "x".repeat(129), email: validEmail, role: "caregiver" },
    { spaceId: SPACE_ID, email: null, role: "caregiver" },
    { spaceId: SPACE_ID, email: "", role: "caregiver" },
    { spaceId: SPACE_ID, email: "not-an-email", role: "caregiver" },
    { spaceId: SPACE_ID, email: "a b@example.test", role: "caregiver" },
    { spaceId: SPACE_ID, email: `${"a".repeat(250)}@example.test`, role: "caregiver" },
    { spaceId: SPACE_ID, email: validEmail, role: "admin" },
    { spaceId: SPACE_ID, email: validEmail, role: "care_recipient" },
    { spaceId: SPACE_ID, email: validEmail, role: "Caregiver" },
    { spaceId: SPACE_ID, email: validEmail },
  ];

  for (const payload of invalidPayloads) {
    const response = await callFunction("createInvitation", payload, adminToken);
    assertHttpsError(response, "INVALID_ARGUMENT");
  }

  assert.deepEqual(await snapshotCounts(), {
    invitations: 0,
    secrets: 0,
    audit: 0,
  });
});

test("creates invitation, hashed secret, and audit event; normalizes email", async () => {
  const adminToken = await seedSpaceAndAdmin();
  const before = Date.now();

  const response = await callFunction(
    "createInvitation",
    {
      spaceId: SPACE_ID,
      email: "  New.Member@Example.TEST  ",
      role: "caregiver",
      uid: "u-spoofed",
      emailOverride: "spoofed@example.test",
      invitedByUid: "u-spoofed",
    },
    adminToken,
  );
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));
  const result = resultOf(response);
  assert.equal(typeof result.invitationId, "string");
  assert.ok(result.invitationId.length > 0);

  const invitation = await getData(
    `spaces/${SPACE_ID}/invitations/${result.invitationId}`,
  );
  assert.equal(invitation.email, "new.member@example.test");
  assert.equal(invitation.role, "caregiver");
  assert.equal(invitation.status, "pending");
  assert.equal(invitation.invitedByUid, ADMIN_UID);
  assert.ok(invitation.createdAt instanceof Timestamp);
  assert.ok(invitation.expiresAt instanceof Timestamp);
  const expiresInMs = invitation.expiresAt.toMillis() - before;
  assert.ok(expiresInMs > 6 * 24 * 60 * 60 * 1000, `expiresAt too soon: ${expiresInMs}`);
  assert.ok(expiresInMs < 8 * 24 * 60 * 60 * 1000, `expiresAt too far: ${expiresInMs}`);

  const secret = await getData(`invitationSecrets/${result.invitationId}`);
  assert.deepEqual(Object.keys(secret).sort(), ["email", "spaceId", "tokenHash"]);
  assert.equal(secret.spaceId, SPACE_ID);
  assert.equal(secret.email, "new.member@example.test");
  assert.match(secret.tokenHash, /^[0-9a-f]{64}$/);

  const audit = await db.collection(`spaces/${SPACE_ID}/audit`).get();
  assert.equal(audit.size, 1);
  const event = audit.docs[0].data();
  assert.equal(event.action, "invitation.created");
  assert.equal(event.actorUid, ADMIN_UID);
  assert.equal(event.entityType, "invitation");
  assert.equal(event.entityId, result.invitationId);
  assert.ok(event.createdAt instanceof Timestamp);
  const eventText = JSON.stringify(event);
  assert.ok(!eventText.includes("new.member@example.test"));
  assert.ok(!eventText.includes(secret.tokenHash));
  assert.ok(!eventText.includes("u-spoofed"));

  assert.deepEqual(await snapshotCounts(), {
    invitations: 1,
    secrets: 1,
    audit: 1,
  });
});

test("refuses a second pending invitation for the same email (case-insensitive)", async () => {
  const adminToken = await seedSpaceAndAdmin();
  const first = await callFunction(
    "createInvitation",
    { spaceId: SPACE_ID, email: "new.member@example.test", role: "caregiver" },
    adminToken,
  );
  assert.equal(first.httpStatus, 200);

  const second = await callFunction(
    "createInvitation",
    { spaceId: SPACE_ID, email: "NEW.MEMBER@example.test", role: "caregiver" },
    adminToken,
  );
  assertHttpsError(second, "ALREADY_EXISTS");
  assert.deepEqual(await snapshotCounts(), {
    invitations: 1,
    secrets: 1,
    audit: 1,
  });

  // Once the first invitation is revoked, a new pending invitation is allowed.
  const firstId = resultOf(first).invitationId;
  await db.doc(`spaces/${SPACE_ID}/invitations/${firstId}`).update({
    status: "revoked",
  });
  const third = await callFunction(
    "createInvitation",
    { spaceId: SPACE_ID, email: "new.member@example.test", role: "caregiver" },
    adminToken,
  );
  assert.equal(third.httpStatus, 200, JSON.stringify(third.body));
  assert.notEqual(resultOf(third).invitationId, firstId);
  assert.deepEqual(await snapshotCounts(), {
    invitations: 2,
    secrets: 2,
    audit: 2,
  });
});

test("two concurrent calls for the same email create only one pending invitation", async () => {
  const adminToken = await seedSpaceAndAdmin();
  const payload = {
    spaceId: SPACE_ID,
    email: "new.member@example.test",
    role: "caregiver",
  };
  const responses = await Promise.all([
    callFunction("createInvitation", payload, adminToken),
    callFunction("createInvitation", payload, adminToken),
  ]);
  const successes = responses.filter((r) => r.httpStatus === 200);
  const failures = responses.filter((r) => r.httpStatus !== 200);
  assert.equal(successes.length, 1, JSON.stringify(responses));
  assert.equal(failures.length, 1, JSON.stringify(responses));
  assertHttpsError(failures[0], "ALREADY_EXISTS");
  assert.deepEqual(await snapshotCounts(), {
    invitations: 1,
    secrets: 1,
    audit: 1,
  });
});

test("invitations for different emails are independent", async () => {
  const adminToken = await seedSpaceAndAdmin();
  const first = await callFunction(
    "createInvitation",
    { spaceId: SPACE_ID, email: "one@example.test", role: "caregiver" },
    adminToken,
  );
  const second = await callFunction(
    "createInvitation",
    { spaceId: SPACE_ID, email: "two@example.test", role: "caregiver" },
    adminToken,
  );
  assert.equal(first.httpStatus, 200);
  assert.equal(second.httpStatus, 200);
  assert.notEqual(resultOf(first).invitationId, resultOf(second).invitationId);
  assert.deepEqual(await snapshotCounts(), {
    invitations: 2,
    secrets: 2,
    audit: 2,
  });
});
