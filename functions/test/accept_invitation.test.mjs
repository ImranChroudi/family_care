import test, { after, before, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { Timestamp } from "firebase-admin/firestore";
import {
  db,
  auth,
  clearAll,
  createUserAndToken,
  createUserTokenWithoutEmail,
  signInWithPassword,
  callFunction,
  resultOf,
  errorOf,
  waitForFunctions,
  getData,
  listIds,
} from "./helpers.mjs";

const SPACE_ID = "space-a";
const INVITATION_ID = "inv-1";
const TOKEN = "valid-invitation-token-123";
const EMAIL = "new.member@example.test";
const INVITEE_UID = "u-invitee";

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

function hash(token) {
  return createHash("sha256").update(token).digest("hex");
}

async function seedInvitation({
  invitationId = INVITATION_ID,
  spaceId = SPACE_ID,
  spaceName = "Family A",
  email = EMAIL,
  role = "caregiver",
  status = "pending",
  expiresAt = Timestamp.fromMillis(Date.now() + 7 * 24 * 60 * 60 * 1000),
  token = TOKEN,
  createSecret = true,
  secretEmail = email,
} = {}) {
  const now = Timestamp.now();
  const spaceRef = db.doc(`spaces/${spaceId}`);
  if (!(await spaceRef.get()).exists) {
    await spaceRef.set({
      name: spaceName,
      createdByUid: "u-admin",
      createdAt: now,
      updatedAt: now,
    });
  }

  const invitationData = {
    email,
    role,
    status,
    invitedByUid: "u-admin",
    expiresAt,
    createdAt: now,
  };
  if (status === "accepted") {
    invitationData.acceptedAt = now;
  }
  await spaceRef.collection("invitations").doc(invitationId).set(invitationData);

  if (createSecret) {
    await db.collection("invitationSecrets").doc(invitationId).set({
      spaceId,
      email: secretEmail,
      tokenHash: hash(token),
    });
  }
  return { invitationData, spaceName };
}

async function createInvitee({
  uid = INVITEE_UID,
  email = EMAIL,
  emailVerified = true,
  displayName = "New Member",
} = {}) {
  await auth.createUser({
    uid,
    email,
    emailVerified,
    displayName,
    password: "TestPassword123!",
  });
  return signInWithPassword(email);
}

async function snapshotCounts() {
  const [members, audit, mirrors] = await Promise.all([
    listIds(`spaces/${SPACE_ID}/members`),
    listIds(`spaces/${SPACE_ID}/audit`),
    listIds(`users/${INVITEE_UID}/spaces`),
  ]);
  return {
    members: members.length,
    audit: audit.length,
    mirrors: mirrors.length,
  };
}

test("unauthenticated call is refused and writes nothing", async () => {
  await seedInvitation();
  const response = await callFunction("acceptInvitation", {
    invitationId: INVITATION_ID,
    token: TOKEN,
  });
  assertHttpsError(response, "UNAUTHENTICATED");

  const invitation = await getData(
    `spaces/${SPACE_ID}/invitations/${INVITATION_ID}`,
  );
  assert.equal(invitation.status, "pending");
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 0,
  });
});

test("input validation rejects invalid payloads and writes nothing", async () => {
  await seedInvitation();
  const token = await createInvitee();

  const invalidPayloads = [
    null,
    [],
    "not-an-object",
    {},
    { invitationId: "", token: TOKEN },
    { invitationId: "inv/1", token: TOKEN },
    { invitationId: INVITATION_ID, token: null },
    { invitationId: INVITATION_ID, token: "" },
    { invitationId: INVITATION_ID, token: "   " },
    { invitationId: INVITATION_ID, token: "has space" },
    { invitationId: INVITATION_ID, token: "x".repeat(513) },
  ];

  for (const payload of invalidPayloads) {
    const response = await callFunction("acceptInvitation", payload, token);
    assertHttpsError(response, "INVALID_ARGUMENT");
  }

  const invitation = await getData(
    `spaces/${SPACE_ID}/invitations/${INVITATION_ID}`,
  );
  assert.equal(invitation.status, "pending");
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 0,
  });
});

test("accepts a pending invitation and creates member, profile, mirror, accepted status, audit", async () => {
  await seedInvitation();
  const token = await createInvitee({ displayName: "New Member" });

  const response = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));
  assert.deepEqual(resultOf(response), { spaceId: SPACE_ID });

  const invitation = await getData(
    `spaces/${SPACE_ID}/invitations/${INVITATION_ID}`,
  );
  assert.equal(invitation.status, "accepted");
  assert.ok(invitation.acceptedAt instanceof Timestamp);
  assert.equal(invitation.email, EMAIL);
  assert.equal(invitation.role, "caregiver");
  assert.equal(invitation.invitedByUid, "u-admin");
  assert.ok(invitation.expiresAt instanceof Timestamp);
  assert.ok(invitation.createdAt instanceof Timestamp);

  const member = await getData(`spaces/${SPACE_ID}/members/${INVITEE_UID}`);
  assert.equal(member.role, "caregiver");
  assert.equal(member.status, "active");
  assert.equal(member.displayName, "New Member");
  assert.ok(member.joinedAt instanceof Timestamp);

  const mirror = await getData(`users/${INVITEE_UID}/spaces/${SPACE_ID}`);
  assert.equal(mirror.spaceId, SPACE_ID);
  assert.equal(mirror.spaceName, "Family A");
  assert.equal(mirror.role, "caregiver");
  assert.ok(mirror.joinedAt instanceof Timestamp);

  const profile = await getData(`users/${INVITEE_UID}`);
  assert.equal(profile.fullName, "New Member");
  assert.equal(profile.email, EMAIL);
  assert.ok(profile.createdAt instanceof Timestamp);
  assert.ok(profile.updatedAt instanceof Timestamp);

  const audit = await db.collection(`spaces/${SPACE_ID}/audit`).get();
  assert.equal(audit.size, 1);
  const event = audit.docs[0].data();
  assert.equal(event.action, "invitation.accepted");
  assert.equal(event.actorUid, INVITEE_UID);
  assert.equal(event.entityType, "invitation");
  assert.equal(event.entityId, INVITATION_ID);
  assert.ok(event.createdAt instanceof Timestamp);
  const eventText = JSON.stringify(event);
  assert.ok(!eventText.includes(EMAIL));
  assert.ok(!eventText.includes(TOKEN));
  assert.ok(!eventText.includes(hash(TOKEN)));

  const secret = await getData(`invitationSecrets/${INVITATION_ID}`);
  assert.deepEqual(Object.keys(secret).sort(), ["email", "spaceId", "tokenHash"]);
  const secretText = JSON.stringify(secret);
  assert.ok(!secretText.includes(TOKEN));

  assert.deepEqual(await snapshotCounts(), {
    members: 1,
    audit: 1,
    mirrors: 1,
  });
});

test("preserves an existing users profile and uses its name for displayName", async () => {
  await seedInvitation();
  const now = Timestamp.now();
  await db.doc(`users/${INVITEE_UID}`).set({
    fullName: "Existing Profile Name",
    email: EMAIL,
    createdAt: now,
    updatedAt: now,
  });
  const token = await createInvitee({ displayName: "Token Name" });

  const response = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));

  const profile = await getData(`users/${INVITEE_UID}`);
  assert.equal(profile.fullName, "Existing Profile Name");
  assert.equal(profile.email, EMAIL);
  assert.equal(profile.createdAt.toMillis(), now.toMillis());

  const member = await getData(`spaces/${SPACE_ID}/members/${INVITEE_UID}`);
  assert.equal(member.displayName, "Existing Profile Name");
});

test("a second accept of the same invitation is refused and writes nothing extra", async () => {
  await seedInvitation();
  const token = await createInvitee();
  const first = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assert.equal(first.httpStatus, 200);

  const second = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assertHttpsError(second, "FAILED_PRECONDITION");
  assert.deepEqual(await snapshotCounts(), {
    members: 1,
    audit: 1,
    mirrors: 1,
  });
});

test("refuses an expired pending invitation", async () => {
  await seedInvitation({
    expiresAt: Timestamp.fromMillis(Date.now() - 60_000),
  });
  const token = await createInvitee();
  const response = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assertHttpsError(response, "FAILED_PRECONDITION");

  const invitation = await getData(
    `spaces/${SPACE_ID}/invitations/${INVITATION_ID}`,
  );
  assert.equal(invitation.status, "pending");
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 0,
  });
});

test("refuses invitations with status expired, revoked, or accepted", async () => {
  for (const status of ["expired", "revoked", "accepted"]) {
    await clearAll();
    await seedInvitation({ status });
    await auth.createUser({
      uid: INVITEE_UID,
      email: EMAIL,
      emailVerified: true,
      displayName: "New Member",
      password: "TestPassword123!",
    });
    const freshToken = await signInWithPassword(EMAIL);
    const response = await callFunction(
      "acceptInvitation",
      { invitationId: INVITATION_ID, token: TOKEN },
      freshToken,
    );
    assertHttpsError(response, "FAILED_PRECONDITION");
    assert.deepEqual(await snapshotCounts(), {
      members: 0,
      audit: 0,
      mirrors: 0,
    });
  }
});

test("refuses a wrong token", async () => {
  await seedInvitation();
  const token = await createInvitee();
  const response = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: "wrong-token" },
    token,
  );
  assertHttpsError(response, "FAILED_PRECONDITION");

  const invitation = await getData(
    `spaces/${SPACE_ID}/invitations/${INVITATION_ID}`,
  );
  assert.equal(invitation.status, "pending");
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 0,
  });
});

test("refuses a verified email that does not match the invitation", async () => {
  await seedInvitation();
  const token = await createInvitee({
    email: "someone.else@example.test",
  });
  const response = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assertHttpsError(response, "PERMISSION_DENIED");

  const invitation = await getData(
    `spaces/${SPACE_ID}/invitations/${INVITATION_ID}`,
  );
  assert.equal(invitation.status, "pending");
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 0,
  });
});

test("refuses an unverified email", async () => {
  await seedInvitation();
  const token = await createInvitee({ emailVerified: false });
  const response = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assertHttpsError(response, "PERMISSION_DENIED");

  const invitation = await getData(
    `spaces/${SPACE_ID}/invitations/${INVITATION_ID}`,
  );
  assert.equal(invitation.status, "pending");
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 0,
  });
});

test("refuses a caller whose token has no email", async () => {
  await seedInvitation();
  const token = await createUserTokenWithoutEmail(INVITEE_UID);
  const response = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assertHttpsError(response, "PERMISSION_DENIED");
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 0,
  });
});

test("refuses a caller who already belongs to a care space", async () => {
  await seedInvitation();
  const now = Timestamp.now();
  await db.doc("spaces/space-b").set({
    name: "Family B",
    createdByUid: INVITEE_UID,
    createdAt: now,
    updatedAt: now,
  });
  await db.doc(`spaces/space-b/members/${INVITEE_UID}`).set({
    role: "admin",
    status: "active",
    displayName: "New Member",
    joinedAt: now,
  });
  await db.doc(`users/${INVITEE_UID}/spaces/space-b`).set({
    spaceId: "space-b",
    spaceName: "Family B",
    role: "admin",
    joinedAt: now,
  });
  const token = await createInvitee();

  const response = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assertHttpsError(response, "FAILED_PRECONDITION");

  const invitation = await getData(
    `spaces/${SPACE_ID}/invitations/${INVITATION_ID}`,
  );
  assert.equal(invitation.status, "pending");
  assert.equal(
    await getData(`spaces/${SPACE_ID}/members/${INVITEE_UID}`),
    null,
  );
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 1,
  });
});

test("refuses missing invitations and missing secrets", async () => {
  const token = await createInvitee();

  const missingBoth = await callFunction(
    "acceptInvitation",
    { invitationId: "missing", token: TOKEN },
    token,
  );
  assertHttpsError(missingBoth, "NOT_FOUND");

  await seedInvitation({ createSecret: false });
  const missingSecret = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assertHttpsError(missingSecret, "NOT_FOUND");

  await clearAll();
  await auth.createUser({
    uid: INVITEE_UID,
    email: EMAIL,
    emailVerified: true,
    displayName: "New Member",
    password: "TestPassword123!",
  });
  const freshToken = await signInWithPassword(EMAIL);
  const now = Timestamp.now();
  await db.collection("invitationSecrets").doc(INVITATION_ID).set({
    spaceId: SPACE_ID,
    email: EMAIL,
    tokenHash: hash(TOKEN),
  });
  await db.doc(`spaces/${SPACE_ID}`).set({
    name: "Family A",
    createdByUid: "u-admin",
    createdAt: now,
    updatedAt: now,
  });
  const missingInvitation = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    freshToken,
  );
  assertHttpsError(missingInvitation, "NOT_FOUND");
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 0,
  });
});

test("refuses unsupported invitation roles and mismatched secret emails", async () => {
  await seedInvitation({ role: "admin" });
  const token = await createInvitee();
  const wrongRole = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    token,
  );
  assertHttpsError(wrongRole, "FAILED_PRECONDITION");

  await clearAll();
  await seedInvitation({ secretEmail: "other@example.test" });
  await auth.createUser({
    uid: INVITEE_UID,
    email: EMAIL,
    emailVerified: true,
    displayName: "New Member",
    password: "TestPassword123!",
  });
  const freshToken = await signInWithPassword(EMAIL);
  const mismatched = await callFunction(
    "acceptInvitation",
    { invitationId: INVITATION_ID, token: TOKEN },
    freshToken,
  );
  assertHttpsError(mismatched, "NOT_FOUND");
  assert.deepEqual(await snapshotCounts(), {
    members: 0,
    audit: 0,
    mirrors: 0,
  });
});
