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
} from "./helpers.mjs";

const SPACE_ID = "space-a";
const OUTSIDER_SPACE_ID = "space-b";
const ADMIN_UID = "u-admin";
const CAREGIVER_UID = "u-caregiver";
const OTHER_CAREGIVER_UID = "u-other-caregiver";
const RECIPIENT_UID = "u-recipient";
const OTHER_RECIPIENT_UID = "u-other-recipient";
const OUTSIDER_UID = "u-outsider";
const DOSE_ID = "med-a_sched-morning_202601010700";
const RECIPIENT_ID = "rec-a";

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

async function seedMember({
  uid,
  email,
  role,
  status = "active",
  spaceId = SPACE_ID,
}) {
  const token = await createUserAndToken({ uid, email });
  await db.doc(`spaces/${spaceId}/members/${uid}`).set({
    role,
    status,
    displayName: `Fictional ${uid}`,
    joinedAt: Timestamp.now(),
  });
  return token;
}

async function seedBase() {
  const now = Timestamp.now();
  await db.doc(`spaces/${SPACE_ID}`).set({
    name: "Family A",
    createdByUid: ADMIN_UID,
    createdAt: now,
    updatedAt: now,
  });
  await db.doc(`spaces/${OUTSIDER_SPACE_ID}`).set({
    name: "Family B",
    createdByUid: OUTSIDER_UID,
    createdAt: now,
    updatedAt: now,
  });
  await db.doc(`spaces/${SPACE_ID}/recipients/${RECIPIENT_ID}`).set({
    fullName: "Fictional Recipient",
    timeZone: "Africa/Casablanca",
    linkedUid: RECIPIENT_UID,
    relationships: { [ADMIN_UID]: "Dad" },
    createdAt: now,
    updatedAt: now,
  });

  const adminToken = await seedMember({
    uid: ADMIN_UID,
    email: "admin@example.test",
    role: "admin",
  });
  const caregiverToken = await seedMember({
    uid: CAREGIVER_UID,
    email: "caregiver@example.test",
    role: "caregiver",
  });
  const otherCaregiverToken = await seedMember({
    uid: OTHER_CAREGIVER_UID,
    email: "other.caregiver@example.test",
    role: "caregiver",
  });
  const recipientToken = await seedMember({
    uid: RECIPIENT_UID,
    email: "recipient@example.test",
    role: "care_recipient",
  });
  const otherRecipientToken = await seedMember({
    uid: OTHER_RECIPIENT_UID,
    email: "other.recipient@example.test",
    role: "care_recipient",
  });
  const outsiderToken = await seedMember({
    uid: OUTSIDER_UID,
    email: "outsider@example.test",
    role: "admin",
    spaceId: OUTSIDER_SPACE_ID,
  });

  return {
    adminToken,
    caregiverToken,
    otherCaregiverToken,
    recipientToken,
    otherRecipientToken,
    outsiderToken,
  };
}

async function seedDose(overrides = {}) {
  await db.doc(`spaces/${SPACE_ID}/doses/${DOSE_ID}`).set({
    medicationId: "med-a",
    scheduleId: "sched-morning",
    recipientId: RECIPIENT_ID,
    medicationName: "Fictional Example Tablet",
    prescribedDosage: "1 tablet (fictional)",
    caregiverUids: [CAREGIVER_UID],
    scheduledAt: Timestamp.fromDate(new Date("2026-01-01T07:00:00Z")),
    localDate: "2026-01-01",
    status: "pending",
    ...overrides,
  });
}

async function getDose() {
  return getData(`spaces/${SPACE_ID}/doses/${DOSE_ID}`);
}

async function getAuditEvents() {
  const snapshot = await db.collection(`spaces/${SPACE_ID}/audit`).get();
  return snapshot.docs.map((document) => ({
    id: document.id,
    ...document.data(),
  }));
}

test("unauthenticated call is refused and writes nothing", async () => {
  await seedBase();
  await seedDose();

  const response = await callFunction("confirmDose", {
    spaceId: SPACE_ID,
    doseId: DOSE_ID,
  });
  assertHttpsError(response, "UNAUTHENTICATED");

  assert.equal((await getDose()).status, "pending");
  assert.deepEqual(await getAuditEvents(), []);
});

test("input validation rejects invalid payloads and writes nothing", async () => {
  const { adminToken } = await seedBase();
  await seedDose();

  const invalidPayloads = [
    null,
    [],
    "not-an-object",
    {},
    { spaceId: "", doseId: DOSE_ID },
    { spaceId: SPACE_ID, doseId: "" },
    { spaceId: "space/a", doseId: DOSE_ID },
    { spaceId: SPACE_ID, doseId: "dose/a" },
    { spaceId: "space a", doseId: DOSE_ID },
    { spaceId: SPACE_ID, doseId: "dose a" },
    { spaceId: "x".repeat(129), doseId: DOSE_ID },
    { spaceId: SPACE_ID, doseId: "x".repeat(129) },
    { spaceId: SPACE_ID, doseId: null },
    { spaceId: SPACE_ID },
    { doseId: DOSE_ID },
  ];

  for (const payload of invalidPayloads) {
    const response = await callFunction("confirmDose", payload, adminToken);
    assertHttpsError(response, "INVALID_ARGUMENT");
  }

  assert.equal((await getDose()).status, "pending");
  assert.deepEqual(await getAuditEvents(), []);
});

test("unauthorized members and outsiders cannot confirm a dose", async () => {
  const tokens = await seedBase();
  const suspendedToken = await seedMember({
    uid: "u-suspended",
    email: "suspended@example.test",
    role: "caregiver",
    status: "suspended",
  });
  const removedAdminToken = await seedMember({
    uid: "u-removed-admin",
    email: "removed.admin@example.test",
    role: "admin",
    status: "removed",
  });
  await seedDose({
    caregiverUids: [
      CAREGIVER_UID,
      "u-suspended",
      "u-removed-admin",
    ],
  });

  const denied = [
    ["outsider", tokens.outsiderToken],
    ["unassigned caregiver", tokens.otherCaregiverToken],
    ["unlinked care recipient", tokens.otherRecipientToken],
    ["suspended caregiver", suspendedToken],
    ["removed admin", removedAdminToken],
  ];

  for (const [label, token] of denied) {
    const response = await callFunction(
      "confirmDose",
      { spaceId: SPACE_ID, doseId: DOSE_ID },
      token,
    );
    assertHttpsError(response, "PERMISSION_DENIED");
    assert.equal((await getDose()).status, "pending", label);
  }

  assert.deepEqual(await getAuditEvents(), []);
});

test("care recipient cannot confirm another recipient's or missing recipient's dose", async () => {
  const { recipientToken } = await seedBase();
  await seedDose({ recipientId: "rec-other" });

  const response = await callFunction(
    "confirmDose",
    { spaceId: SPACE_ID, doseId: DOSE_ID },
    recipientToken,
  );
  assertHttpsError(response, "PERMISSION_DENIED");
  assert.equal((await getDose()).status, "pending");
  assert.deepEqual(await getAuditEvents(), []);
});

test("admin confirms a pending dose with server time, confirmer, and generic audit", async () => {
  const { adminToken } = await seedBase();
  await seedDose();
  const before = Date.now();

  const response = await callFunction(
    "confirmDose",
    { spaceId: SPACE_ID, doseId: DOSE_ID, uid: "u-spoofed" },
    adminToken,
  );
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));
  assert.deepEqual(resultOf(response), {
    doseId: DOSE_ID,
    status: "taken",
  });

  const dose = await getDose();
  assert.equal(dose.status, "taken");
  assert.equal(dose.confirmedByUid, ADMIN_UID);
  assert.ok(dose.confirmedAt instanceof Timestamp);
  assert.ok(dose.confirmedAt.toMillis() >= before - 1000);
  assert.ok(dose.confirmedAt.toMillis() <= Date.now() + 1000);
  assert.deepEqual(Object.keys(dose).sort(), [
    "caregiverUids",
    "confirmedAt",
    "confirmedByUid",
    "localDate",
    "medicationId",
    "medicationName",
    "prescribedDosage",
    "recipientId",
    "scheduleId",
    "scheduledAt",
    "status",
  ]);
  assert.equal(dose.medicationName, "Fictional Example Tablet");
  assert.equal(dose.prescribedDosage, "1 tablet (fictional)");

  const events = await getAuditEvents();
  assert.equal(events.length, 1);
  const event = events[0];
  assert.equal(event.action, "dose.confirmed");
  assert.equal(event.actorUid, ADMIN_UID);
  assert.equal(event.entityType, "dose");
  assert.equal(event.entityId, DOSE_ID);
  assert.ok(event.createdAt instanceof Timestamp);
  assert.deepEqual(Object.keys(event).sort(), [
    "action",
    "actorUid",
    "createdAt",
    "entityId",
    "entityType",
    "id",
  ]);
  const auditText = JSON.stringify(events);
  assert.ok(!auditText.includes("Fictional Example Tablet"));
  assert.ok(!auditText.includes("1 tablet (fictional)"));
  assert.ok(!auditText.includes("@example.test"));
});

test("assigned active caregiver can confirm a pending dose", async () => {
  const { caregiverToken } = await seedBase();
  await seedDose();

  const response = await callFunction(
    "confirmDose",
    { spaceId: SPACE_ID, doseId: DOSE_ID },
    caregiverToken,
  );
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));

  const dose = await getDose();
  assert.equal(dose.status, "taken");
  assert.equal(dose.confirmedByUid, CAREGIVER_UID);
  const events = await getAuditEvents();
  assert.equal(events.length, 1);
  assert.equal(events[0].actorUid, CAREGIVER_UID);
});

test("recipient's linked account can confirm a pending dose", async () => {
  const { recipientToken } = await seedBase();
  await seedDose();

  const response = await callFunction(
    "confirmDose",
    { spaceId: SPACE_ID, doseId: DOSE_ID },
    recipientToken,
  );
  assert.equal(response.httpStatus, 200, JSON.stringify(response.body));

  const dose = await getDose();
  assert.equal(dose.status, "taken");
  assert.equal(dose.confirmedByUid, RECIPIENT_UID);
  const events = await getAuditEvents();
  assert.equal(events.length, 1);
  assert.equal(events[0].actorUid, RECIPIENT_UID);
});

for (const status of ["taken", "unconfirmed", "cancelled"]) {
  test(`non-pending dose with status "${status}" is refused`, async () => {
    const { adminToken } = await seedBase();
    await seedDose({ status });

    const response = await callFunction(
      "confirmDose",
      { spaceId: SPACE_ID, doseId: DOSE_ID },
      adminToken,
    );
    assertHttpsError(response, "FAILED_PRECONDITION");

    const dose = await getDose();
    assert.equal(dose.status, status);
    assert.equal(dose.confirmedByUid, undefined);
    assert.equal(dose.confirmedAt, undefined);
    assert.deepEqual(await getAuditEvents(), []);
  });
}

test("missing or malformed doses are refused without audit events", async () => {
  const { adminToken } = await seedBase();

  const missingResponse = await callFunction(
    "confirmDose",
    { spaceId: SPACE_ID, doseId: DOSE_ID },
    adminToken,
  );
  assertHttpsError(missingResponse, "NOT_FOUND");

  await seedDose({ medicationId: "" });
  const malformedResponse = await callFunction(
    "confirmDose",
    { spaceId: SPACE_ID, doseId: DOSE_ID },
    adminToken,
  );
  assertHttpsError(malformedResponse, "FAILED_PRECONDITION");
  assert.equal((await getDose()).status, "pending");
  assert.deepEqual(await getAuditEvents(), []);
});

test("double confirm confirms once and keeps the first confirmer", async () => {
  const { adminToken, caregiverToken } = await seedBase();
  await seedDose();

  const first = await callFunction(
    "confirmDose",
    { spaceId: SPACE_ID, doseId: DOSE_ID },
    adminToken,
  );
  assert.equal(first.httpStatus, 200, JSON.stringify(first.body));
  const afterFirst = await getDose();

  const second = await callFunction(
    "confirmDose",
    { spaceId: SPACE_ID, doseId: DOSE_ID },
    caregiverToken,
  );
  assertHttpsError(second, "FAILED_PRECONDITION");

  const afterSecond = await getDose();
  assert.equal(afterSecond.status, "taken");
  assert.equal(afterSecond.confirmedByUid, ADMIN_UID);
  assert.equal(
    afterSecond.confirmedAt.toMillis(),
    afterFirst.confirmedAt.toMillis(),
  );
  const events = await getAuditEvents();
  assert.equal(events.length, 1);
  assert.equal(events[0].actorUid, ADMIN_UID);
});

test("concurrent confirm calls succeed once and write one audit event", async () => {
  const { adminToken, caregiverToken } = await seedBase();
  await seedDose();

  const responses = await Promise.all([
    callFunction(
      "confirmDose",
      { spaceId: SPACE_ID, doseId: DOSE_ID },
      adminToken,
    ),
    callFunction(
      "confirmDose",
      { spaceId: SPACE_ID, doseId: DOSE_ID },
      caregiverToken,
    ),
  ]);

  const successes = responses.filter(
    (response) => response.httpStatus === 200,
  );
  const failures = responses.filter((response) => response.httpStatus !== 200);
  assert.equal(successes.length, 1, JSON.stringify(responses));
  assert.equal(failures.length, 1, JSON.stringify(responses));
  assertHttpsError(failures[0], "FAILED_PRECONDITION");

  const dose = await getDose();
  assert.equal(dose.status, "taken");
  const events = await getAuditEvents();
  assert.equal(events.length, 1);
  assert.equal(events[0].action, "dose.confirmed");
  assert.equal(events[0].actorUid, dose.confirmedByUid);
  assert.ok(
    dose.confirmedByUid === ADMIN_UID ||
      dose.confirmedByUid === CAREGIVER_UID,
  );
});
