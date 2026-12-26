import test, { after, before, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { Timestamp } from "firebase-admin/firestore";
import {
  db,
  clearAll,
  createUserAndToken,
  createUserTokenWithoutEmail,
  callFunction,
  resultOf,
  errorOf,
  waitForFunctions,
  getData,
  listIds,
  VALID_INPUT,
} from "./helpers.mjs";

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

test("unauthenticated call is refused and writes nothing", async () => {
  const noAuth = await callFunction("createFamilySpace", VALID_INPUT);
  assertHttpsError(noAuth, "UNAUTHENTICATED");

  // The callable emulator does not verify token signatures the way production
  // does; a malformed bearer token reaches the function as an auth context
  // without an email and is refused there. Either way it must fail and write
  // nothing (production rejects it before invocation with UNAUTHENTICATED).
  const badAuth = await callFunction("createFamilySpace", VALID_INPUT, "not-a-token");
  assert.ok(errorOf(badAuth), `Expected an error, got: ${JSON.stringify(badAuth.body)}`);
  assert.notEqual(badAuth.httpStatus, 200);

  assert.deepEqual(await listIds("spaces"), []);
  assert.deepEqual(await listIds("users"), []);
});

test("createFamilySpace creates exactly the expected documents in one call", async () => {
  const uid = "u-sara";
  const email = "sara@example.test";
  const token = await createUserAndToken({ uid, email });

  const response = await callFunction("createFamilySpace", VALID_INPUT, token);
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));
  const result = resultOf(response);
  assert.equal(typeof result.spaceId, "string");
  assert.ok(result.spaceId.length > 0);
  assert.equal(typeof result.recipientId, "string");
  assert.ok(result.recipientId.length > 0);

  const { spaceId, recipientId } = result;

  const user = await getData(`users/${uid}`);
  assert.ok(user);
  assert.deepEqual(Object.keys(user).sort(), [
    "createdAt",
    "email",
    "fullName",
    "updatedAt",
  ]);
  assert.equal(user.fullName, VALID_INPUT.fullName);
  assert.equal(user.email, email);
  assert.ok(user.createdAt instanceof Timestamp);
  assert.ok(user.updatedAt instanceof Timestamp);

  const space = await getData(`spaces/${spaceId}`);
  assert.ok(space);
  assert.deepEqual(Object.keys(space).sort(), [
    "createdAt",
    "createdByUid",
    "name",
    "updatedAt",
  ]);
  assert.equal(space.name, VALID_INPUT.spaceName);
  assert.equal(space.createdByUid, uid);
  assert.ok(space.createdAt instanceof Timestamp);

  const member = await getData(`spaces/${spaceId}/members/${uid}`);
  assert.ok(member);
  assert.deepEqual(Object.keys(member).sort(), [
    "displayName",
    "joinedAt",
    "role",
    "status",
  ]);
  assert.equal(member.role, "admin");
  assert.equal(member.status, "active");
  assert.equal(member.displayName, VALID_INPUT.fullName);
  assert.ok(member.joinedAt instanceof Timestamp);

  const recipient = await getData(`spaces/${spaceId}/recipients/${recipientId}`);
  assert.ok(recipient);
  assert.deepEqual(Object.keys(recipient).sort(), [
    "createdAt",
    "fullName",
    "relationships",
    "timeZone",
    "updatedAt",
  ]);
  assert.equal(recipient.fullName, VALID_INPUT.recipientName);
  assert.equal(recipient.timeZone, "Africa/Casablanca");
  assert.deepEqual(recipient.relationships, { [uid]: VALID_INPUT.relationshipLabel });
  assert.equal("dateOfBirth" in recipient, false);
  assert.equal("linkedUid" in recipient, false);
  assert.ok(recipient.createdAt instanceof Timestamp);

  const mirror = await getData(`users/${uid}/spaces/${spaceId}`);
  assert.ok(mirror);
  assert.deepEqual(Object.keys(mirror).sort(), [
    "joinedAt",
    "role",
    "spaceId",
    "spaceName",
  ]);
  assert.equal(mirror.spaceId, spaceId);
  assert.equal(mirror.spaceName, VALID_INPUT.spaceName);
  assert.equal(mirror.role, "admin");
  assert.ok(mirror.joinedAt instanceof Timestamp);

  const auditIds = await listIds(`spaces/${spaceId}/audit`);
  assert.equal(auditIds.length, 1);
  const audit = await getData(`spaces/${spaceId}/audit/${auditIds[0]}`);
  assert.deepEqual(Object.keys(audit).sort(), [
    "action",
    "actorUid",
    "createdAt",
    "entityId",
    "entityType",
  ]);
  assert.equal(audit.action, "space.created");
  assert.equal(audit.actorUid, uid);
  assert.equal(audit.entityType, "space");
  assert.equal(audit.entityId, spaceId);
  assert.ok(audit.createdAt instanceof Timestamp);
  assert.equal(JSON.stringify(audit).includes(email), false);
  assert.equal(JSON.stringify(audit).includes(VALID_INPUT.fullName), false);

  // Exactly the expected documents exist; no duplicates or stray writes.
  assert.deepEqual(await listIds("spaces"), [spaceId]);
  assert.deepEqual(await listIds("users"), [uid]);
  assert.deepEqual(await listIds(`users/${uid}/spaces`), [spaceId]);
  assert.deepEqual(await listIds(`spaces/${spaceId}/members`), [uid]);
  assert.deepEqual(await listIds(`spaces/${spaceId}/recipients`), [recipientId]);
  assert.deepEqual(await listIds(`spaces/${spaceId}/audit`), auditIds);
  assert.deepEqual(await listIds(`spaces/${spaceId}/invitations`), []);
});

test("createFamilySpace trims input values before storing", async () => {
  const uid = "u-trim";
  const token = await createUserAndToken({ uid, email: "trim@example.test" });
  const response = await callFunction(
    "createFamilySpace",
    {
      spaceName: "  Family of Youssef  ",
      recipientName: "  Youssef Bennani  ",
      relationshipLabel: "  Dad  ",
      fullName: "  Sara Bennani  ",
    },
    token,
  );
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));
  const { spaceId, recipientId } = resultOf(response);
  assert.equal((await getData(`spaces/${spaceId}`)).name, "Family of Youssef");
  assert.equal((await getData(`users/${uid}`)).fullName, "Sara Bennani");
  assert.equal(
    (await getData(`spaces/${spaceId}/recipients/${recipientId}`)).fullName,
    "Youssef Bennani",
  );
  assert.deepEqual(
    (await getData(`spaces/${spaceId}/recipients/${recipientId}`)).relationships,
    { [uid]: "Dad" },
  );
});

test("client-supplied uid, role, and email in the payload are ignored and never stored", async () => {
  const uid = "u-real-caller";
  const email = "real.caller@example.test";
  const token = await createUserAndToken({ uid, email });

  const response = await callFunction(
    "createFamilySpace",
    {
      ...VALID_INPUT,
      uid: "u-attacker",
      role: "care_recipient",
      email: "attacker@example.test",
      spaceId: "evil-space",
      createdAt: "2020-01-01T00:00:00Z",
    },
    token,
  );
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));
  const { spaceId, recipientId } = resultOf(response);
  assert.notEqual(spaceId, "evil-space");
  assert.notEqual(uid, "u-attacker");

  assert.equal(await getData("users/u-attacker"), null);
  assert.equal(await getData("spaces/evil-space"), null);

  const user = await getData(`users/${uid}`);
  assert.equal(user.email, email);
  assert.deepEqual(await listIds("users"), [uid]);

  const member = await getData(`spaces/${spaceId}/members/${uid}`);
  assert.equal(member.role, "admin");
  assert.equal(await getData(`spaces/${spaceId}/members/u-attacker`), null);

  const recipient = await getData(`spaces/${spaceId}/recipients/${recipientId}`);
  assert.deepEqual(Object.keys(recipient.relationships), [uid]);

  const mirror = await getData(`users/${uid}/spaces/${spaceId}`);
  assert.equal(mirror.role, "admin");

  const auditIds = await listIds(`spaces/${spaceId}/audit`);
  const audit = await getData(`spaces/${spaceId}/audit/${auditIds[0]}`);
  assert.equal(audit.actorUid, uid);

  // The legitimate token email belongs only in the private user profile.
  assert.equal(user.email, email);
  const otherDocuments = JSON.stringify({ member, recipient, mirror, audit });
  assert.equal(otherDocuments.includes("attacker@example.test"), false);
  assert.equal(otherDocuments.includes(email), false);
  assert.equal(otherDocuments.includes("u-attacker"), false);
  assert.equal(otherDocuments.includes("care_recipient"), false);
  assert.equal(otherDocuments.includes("evil-space"), false);
});

test("email comes only from request.auth.token.email; token without email is refused even if payload has one", async () => {
  const token = await createUserTokenWithoutEmail("u-no-email");
  const response = await callFunction(
    "createFamilySpace",
    { ...VALID_INPUT, email: "payload@example.test" },
    token,
  );
  assertHttpsError(response, "FAILED_PRECONDITION");
  assert.deepEqual(await listIds("spaces"), []);
  assert.deepEqual(await listIds("users"), []);
});

test("input validation rejects invalid payloads and writes nothing", async () => {
  const token = await createUserAndToken({ uid: "u-validation", email: "validation@example.test" });

  const cases = [
    ["null payload", null],
    ["array payload", ["x"]],
    ["string payload", "hello"],
    ["empty object", {}],
    ["missing spaceName", { recipientName: "R", relationshipLabel: "Dad", fullName: "F" }],
    ["missing recipientName", { spaceName: "S", relationshipLabel: "Dad", fullName: "F" }],
    ["missing relationshipLabel", { spaceName: "S", recipientName: "R", fullName: "F" }],
    ["missing fullName", { spaceName: "S", recipientName: "R", relationshipLabel: "Dad" }],
    ["number spaceName", { ...VALID_INPUT, spaceName: 12 }],
    ["null spaceName", { ...VALID_INPUT, spaceName: null }],
    ["number recipientName", { ...VALID_INPUT, recipientName: 12 }],
    ["null relationshipLabel", { ...VALID_INPUT, relationshipLabel: null }],
    ["number fullName", { ...VALID_INPUT, fullName: 12 }],
    ["empty spaceName", { ...VALID_INPUT, spaceName: "" }],
    ["whitespace recipientName", { ...VALID_INPUT, recipientName: "   " }],
    ["empty relationshipLabel", { ...VALID_INPUT, relationshipLabel: "" }],
    ["whitespace fullName", { ...VALID_INPUT, fullName: " \t " }],
    ["spaceName too long", { ...VALID_INPUT, spaceName: "a".repeat(101) }],
    ["recipientName too long", { ...VALID_INPUT, recipientName: "a".repeat(101) }],
    ["relationshipLabel too long", { ...VALID_INPUT, relationshipLabel: "a".repeat(41) }],
    ["fullName too long", { ...VALID_INPUT, fullName: "a".repeat(101) }],
    ["control character in fullName", { ...VALID_INPUT, fullName: "Sara\nBennani" }],
  ];

  for (const [label, payload] of cases) {
    const response = await callFunction("createFamilySpace", payload, token);
    assertHttpsError(response, "INVALID_ARGUMENT");
    assert.ok(errorOf(response).message.length > 0, label);
  }

  assert.deepEqual(await listIds("spaces"), []);
  assert.deepEqual(await listIds("users"), []);
});

test("refuses a user who already has a space", async () => {
  const uid = "u-twice";
  const token = await createUserAndToken({ uid, email: "twice@example.test" });

  const first = await callFunction("createFamilySpace", VALID_INPUT, token);
  assert.equal(first.httpStatus, 200, JSON.stringify(first.body));
  const { spaceId } = resultOf(first);
  const before = {
    spaces: await listIds("spaces"),
    mirrors: await listIds(`users/${uid}/spaces`),
    recipients: await listIds(`spaces/${spaceId}/recipients`),
    audit: await listIds(`spaces/${spaceId}/audit`),
  };

  const second = await callFunction("createFamilySpace", VALID_INPUT, token);
  assertHttpsError(second, "FAILED_PRECONDITION");

  assert.deepEqual(await listIds("spaces"), before.spaces);
  assert.deepEqual(await listIds(`users/${uid}/spaces`), before.mirrors);
  assert.deepEqual(await listIds(`spaces/${spaceId}/recipients`), before.recipients);
  assert.deepEqual(await listIds(`spaces/${spaceId}/audit`), before.audit);
});

test("refuses a user whose mirror already exists even without a full space document", async () => {
  const uid = "u-mirror-only";
  const token = await createUserAndToken({ uid, email: "mirror@example.test" });
  await db.doc(`users/${uid}/spaces/space-old`).set({
    spaceId: "space-old",
    spaceName: "Old Space",
    role: "admin",
    joinedAt: Timestamp.now(),
  });

  const response = await callFunction("createFamilySpace", VALID_INPUT, token);
  assertHttpsError(response, "FAILED_PRECONDITION");
  assert.equal(await getData(`users/${uid}`), null);
  assert.deepEqual(await listIds("spaces"), []);
});

test("preserves an existing users/{uid} profile and uses its name as displayName", async () => {
  const uid = "u-existing";
  const createdAt = Timestamp.fromDate(new Date("2026-01-01T10:00:00Z"));
  const token = await createUserAndToken({ uid, email: "existing@example.test" });
  await db.doc(`users/${uid}`).set({
    fullName: "Existing Name",
    email: "old.email@example.test",
    createdAt,
    updatedAt: createdAt,
  });

  const response = await callFunction(
    "createFamilySpace",
    { ...VALID_INPUT, fullName: "Input Name" },
    token,
  );
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));
  const { spaceId } = resultOf(response);

  const user = await getData(`users/${uid}`);
  assert.equal(user.fullName, "Existing Name");
  assert.equal(user.email, "old.email@example.test");
  assert.equal(user.createdAt.toMillis(), createdAt.toMillis());
  assert.ok(user.updatedAt.toMillis() >= createdAt.toMillis());

  const member = await getData(`spaces/${spaceId}/members/${uid}`);
  assert.equal(member.displayName, "Existing Name");

  const space = await getData(`spaces/${spaceId}`);
  assert.equal(space.name, VALID_INPUT.spaceName);
});

test("two concurrent calls by the same user create exactly one space", async () => {
  const uid = "u-concurrent";
  const token = await createUserAndToken({ uid, email: "concurrent@example.test" });

  const [a, b] = await Promise.all([
    callFunction("createFamilySpace", VALID_INPUT, token),
    callFunction("createFamilySpace", VALID_INPUT, token),
  ]);

  const successes = [a, b].filter((r) => r.httpStatus === 200);
  const failures = [a, b].filter((r) => r.httpStatus !== 200);
  assert.equal(successes.length, 1, JSON.stringify({ a, b }));
  assert.equal(failures.length, 1, JSON.stringify({ a, b }));
  assertHttpsError(failures[0], "FAILED_PRECONDITION");

  const spaces = await listIds("spaces");
  assert.equal(spaces.length, 1);
  const mirrors = await listIds(`users/${uid}/spaces`);
  assert.equal(mirrors.length, 1);
  assert.equal(mirrors[0], spaces[0]);
  assert.equal((await listIds(`spaces/${spaces[0]}/recipients`)).length, 1);
  assert.equal((await listIds(`spaces/${spaces[0]}/audit`)).length, 1);
  assert.equal((await listIds(`spaces/${spaces[0]}/members`)).length, 1);
});

test("ping still works for an authenticated caller", async () => {
  const token = await createUserAndToken({ uid: "u-ping", email: "ping@example.test" });
  const response = await callFunction("ping", {}, token);
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));
  assert.deepEqual(resultOf(response), { ok: true });
});
