import test, { after, before, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { Timestamp } from "firebase-admin/firestore";
import {
  db,
  clearAll,
  createUserAndToken,
  callFunction,
  callScheduledFunction,
  errorOf,
  waitForFunctions,
  getData,
} from "./helpers.mjs";

const SPACE_ID = "space-a";
const RECIPIENT_ID = "rec-a";
const MEDICATION_ID = "med-a";
const ADMIN_UID = "u-admin";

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

function at(iso) {
  return Timestamp.fromDate(new Date(iso));
}

async function seedSpace({
  spaceId = SPACE_ID,
  recipientId = RECIPIENT_ID,
  timeZone = "Africa/Casablanca",
} = {}) {
  const now = at("2025-12-01T00:00:00Z");
  await db.doc(`spaces/${spaceId}`).set({
    name: "Fictional Family",
    createdByUid: ADMIN_UID,
    createdAt: now,
    updatedAt: now,
  });
  const recipient = {
    fullName: "Fictional Recipient",
    linkedUid: "u-recipient",
    relationships: { [ADMIN_UID]: "Dad" },
    createdAt: now,
    updatedAt: now,
  };
  if (timeZone !== undefined) {
    recipient.timeZone = timeZone;
  }
  await db.doc(`spaces/${spaceId}/recipients/${recipientId}`).set(recipient);
}

function schedule({
  id = "sched-morning",
  localTime = "08:00",
  recurrenceType = "daily",
  weekdays,
  startDate = at("2025-12-31T00:00:00Z"),
  endDate,
  active = true,
} = {}) {
  const value = {
    id,
    localTime,
    recurrenceType,
    startDate,
    active,
  };
  if (recurrenceType === "weekdays") {
    value.weekdays = weekdays ?? [1, 2, 3, 4, 5];
  }
  if (endDate) {
    value.endDate = endDate;
  }
  return value;
}

async function seedMedication({
  spaceId = SPACE_ID,
  medicationId = MEDICATION_ID,
  recipientId = RECIPIENT_ID,
  name = "Fictional Example Tablet",
  prescribedDosage = "1 tablet (fictional)",
  status = "active",
  caregiverUids = [ADMIN_UID, "u-caregiver"],
  schedules = [schedule()],
  startDate,
  endDate,
} = {}) {
  const now = at("2025-12-31T00:00:00Z");
  const data = {
    recipientId,
    name,
    prescribedDosage,
    status,
    caregiverUids,
    schedules,
    createdByUid: ADMIN_UID,
    createdAt: now,
    updatedAt: now,
  };
  if (startDate) {
    data.startDate = startDate;
  }
  if (endDate) {
    data.endDate = endDate;
  }
  await db
    .doc(`spaces/${spaceId}/medications/${medicationId}`)
    .set(data);
}

async function seedDose({
  spaceId = SPACE_ID,
  doseId,
  scheduledAt,
  status = "pending",
  extra = {},
}) {
  const data = {
    medicationId: MEDICATION_ID,
    scheduleId: "sched-morning",
    recipientId: RECIPIENT_ID,
    medicationName: "Fictional Example Tablet",
    prescribedDosage: "1 tablet (fictional)",
    caregiverUids: [ADMIN_UID],
    scheduledAt,
    localDate: "2026-01-10",
    status,
    ...extra,
  };
  await db.doc(`spaces/${spaceId}/doses/${doseId}`).set(data);
}

async function listDoseIds(spaceId = SPACE_ID) {
  const snap = await db.collection(`spaces/${spaceId}/doses`).get();
  return snap.docs.map((doc) => doc.id).sort();
}

async function runJob(name, scheduleTime) {
  const response = await callScheduledFunction(name, { scheduleTime });
  assert.equal(
    response.httpStatus,
    200,
    JSON.stringify(response.body),
  );
  return response;
}

test("generateDoses creates daily and weekday doses for seven local days with snapshot fields", async () => {
  await seedSpace();
  await seedMedication({
    schedules: [
      schedule({ id: "sched-morning", localTime: "08:00" }),
      schedule({
        id: "sched-evening",
        localTime: "20:00",
        recurrenceType: "weekdays",
        weekdays: [1, 2, 3, 4, 5],
      }),
    ],
  });

  // 2026-01-05 is a Monday in Casablanca (UTC+1).
  await runJob("generateDoses", "2026-01-05T10:00:00Z");

  const ids = await listDoseIds();
  const dailyIds = ids.filter((id) => id.includes("_sched-morning_"));
  const weekdayIds = ids.filter((id) => id.includes("_sched-evening_"));
  assert.equal(dailyIds.length, 7);
  assert.equal(weekdayIds.length, 5);
  assert.equal(ids.length, 12);

  assert.deepEqual(dailyIds, [
    "med-a_sched-morning_202601050700",
    "med-a_sched-morning_202601060700",
    "med-a_sched-morning_202601070700",
    "med-a_sched-morning_202601080700",
    "med-a_sched-morning_202601090700",
    "med-a_sched-morning_202601100700",
    "med-a_sched-morning_202601110700",
  ]);
  assert.deepEqual(weekdayIds, [
    "med-a_sched-evening_202601051900",
    "med-a_sched-evening_202601061900",
    "med-a_sched-evening_202601071900",
    "med-a_sched-evening_202601081900",
    "med-a_sched-evening_202601091900",
  ]);

  const dose = await getData(
    `spaces/${SPACE_ID}/doses/med-a_sched-morning_202601050700`,
  );
  assert.ok(dose);
  assert.deepEqual(Object.keys(dose).sort(), [
    "caregiverUids",
    "localDate",
    "medicationId",
    "medicationName",
    "prescribedDosage",
    "recipientId",
    "scheduleId",
    "scheduledAt",
    "status",
  ]);
  assert.equal(dose.medicationId, MEDICATION_ID);
  assert.equal(dose.scheduleId, "sched-morning");
  assert.equal(dose.recipientId, RECIPIENT_ID);
  assert.equal(dose.medicationName, "Fictional Example Tablet");
  assert.equal(dose.prescribedDosage, "1 tablet (fictional)");
  assert.deepEqual(dose.caregiverUids, [ADMIN_UID, "u-caregiver"]);
  assert.ok(dose.scheduledAt instanceof Timestamp);
  assert.equal(dose.scheduledAt.toDate().toISOString(), "2026-01-05T07:00:00.000Z");
  assert.equal(dose.localDate, "2026-01-05");
  assert.equal(dose.status, "pending");
  assert.equal("confirmedByUid" in dose, false);
  assert.equal("confirmedAt" in dose, false);
});

test("running generateDoses twice creates no duplicates and never overwrites dose history", async () => {
  await seedSpace();
  await seedMedication();
  const scheduleTime = "2026-01-05T10:00:00Z";

  await runJob("generateDoses", scheduleTime);
  const firstIds = await listDoseIds();
  assert.equal(firstIds.length, 7);

  const takenId = "med-a_sched-morning_202601050700";
  const confirmedAt = at("2026-01-05T07:05:00Z");
  await db.doc(`spaces/${SPACE_ID}/doses/${takenId}`).update({
    status: "taken",
    confirmedByUid: ADMIN_UID,
    confirmedAt,
  });
  await db.doc(`spaces/${SPACE_ID}/medications/${MEDICATION_ID}`).update({
    name: "Renamed Fictional Tablet",
    prescribedDosage: "2 tablets (fictional)",
  });

  await runJob("generateDoses", scheduleTime);
  await runJob("generateDoses", scheduleTime);

  assert.deepEqual(await listDoseIds(), firstIds);
  const taken = await getData(`spaces/${SPACE_ID}/doses/${takenId}`);
  assert.equal(taken.status, "taken");
  assert.equal(taken.confirmedByUid, ADMIN_UID);
  assert.ok(taken.confirmedAt instanceof Timestamp);
  assert.equal(taken.confirmedAt.toDate().toISOString(), "2026-01-05T07:05:00.000Z");

  const pending = await getData(
    `spaces/${SPACE_ID}/doses/med-a_sched-morning_202601060700`,
  );
  assert.equal(pending.status, "pending");
  assert.equal(pending.medicationName, "Fictional Example Tablet");
  assert.equal(pending.prescribedDosage, "1 tablet (fictional)");
});

test("generateDoses respects schedule end dates, inactive schedules, and paused medications", async () => {
  await seedSpace();
  await seedMedication({
    medicationId: "med-bounded",
    schedules: [
      schedule({
        id: "sched-ended",
        localTime: "08:00",
        endDate: at("2026-01-07T07:00:00Z"),
      }),
      schedule({
        id: "sched-inactive",
        localTime: "09:00",
        active: false,
      }),
      schedule({
        id: "sched-weekend",
        localTime: "10:00",
        recurrenceType: "weekdays",
        weekdays: [6, 7],
        endDate: at("2026-01-10T09:00:00Z"),
      }),
      schedule({
        id: "sched-bad-time",
        localTime: "8:00",
      }),
    ],
  });
  await seedMedication({
    medicationId: "med-paused",
    status: "paused",
    schedules: [schedule({ id: "sched-paused" })],
  });
  await seedMedication({
    medicationId: "med-med-end",
    endDate: at("2026-01-06T23:59:59Z"),
    schedules: [schedule({ id: "sched-med-end", localTime: "08:00" })],
  });

  await runJob("generateDoses", "2026-01-05T10:00:00Z");

  const ids = await listDoseIds();
  assert.deepEqual(ids, [
    "med-bounded_sched-ended_202601050700",
    "med-bounded_sched-ended_202601060700",
    "med-bounded_sched-ended_202601070700",
    "med-bounded_sched-weekend_202601100900",
    "med-med-end_sched-med-end_202601050700",
    "med-med-end_sched-med-end_202601060700",
  ]);
  assert.equal(ids.some((id) => id.includes("sched-inactive")), false);
  assert.equal(ids.some((id) => id.includes("sched-bad-time")), false);
  assert.equal(ids.some((id) => id.includes("sched-paused")), false);
  assert.equal(ids.some((id) => id.includes("med-paused")), false);
});

test("generateDoses follows daylight-saving changes in the recipient time zone", async () => {
  await seedSpace({ timeZone: "America/New_York" });
  await seedMedication({
    schedules: [schedule({ id: "sched-morning", localTime: "08:00" })],
  });

  await runJob("generateDoses", "2026-03-07T12:00:00Z");

  const ids = await listDoseIds();
  assert.equal(ids.length, 7);
  assert.ok(ids.includes("med-a_sched-morning_202603071300"));
  assert.ok(ids.includes("med-a_sched-morning_202603081200"));

  const beforeChange = await getData(
    `spaces/${SPACE_ID}/doses/med-a_sched-morning_202603071300`,
  );
  assert.equal(beforeChange.localDate, "2026-03-07");
  assert.equal(
    beforeChange.scheduledAt.toDate().toISOString(),
    "2026-03-07T13:00:00.000Z",
  );

  const afterChange = await getData(
    `spaces/${SPACE_ID}/doses/med-a_sched-morning_202603081200`,
  );
  assert.equal(afterChange.localDate, "2026-03-08");
  assert.equal(
    afterChange.scheduledAt.toDate().toISOString(),
    "2026-03-08T12:00:00.000Z",
  );
});

test("generateDoses falls back to Africa/Casablanca when recipient time zone is missing", async () => {
  await seedSpace({ timeZone: undefined });
  await seedMedication({
    schedules: [schedule({ id: "sched-morning", localTime: "08:00" })],
  });

  await runJob("generateDoses", "2026-01-05T10:00:00Z");

  const ids = await listDoseIds();
  assert.equal(ids.length, 7);
  assert.ok(ids.includes("med-a_sched-morning_202601050700"));
});

test("markMissedDoses marks only pending doses older than two hours as unconfirmed", async () => {
  await seedSpace();
  const confirmedAt = at("2026-01-09T07:05:00Z");
  await seedDose({
    doseId: "dose-old-pending",
    scheduledAt: at("2026-01-10T09:59:00Z"),
  });
  await seedDose({
    doseId: "dose-boundary-pending",
    scheduledAt: at("2026-01-10T10:00:00Z"),
  });
  await seedDose({
    doseId: "dose-recent-pending",
    scheduledAt: at("2026-01-10T10:00:01Z"),
  });
  await seedDose({
    doseId: "dose-old-taken",
    scheduledAt: at("2026-01-09T07:00:00Z"),
    status: "taken",
    extra: { confirmedByUid: ADMIN_UID, confirmedAt },
  });
  await seedDose({
    doseId: "dose-old-unconfirmed",
    scheduledAt: at("2026-01-09T08:00:00Z"),
    status: "unconfirmed",
  });

  await runJob("markMissedDoses", "2026-01-10T12:00:00Z");

  const oldPending = await getData(
    `spaces/${SPACE_ID}/doses/dose-old-pending`,
  );
  assert.equal(oldPending.status, "unconfirmed");
  assert.equal("confirmedByUid" in oldPending, false);
  assert.equal("confirmedAt" in oldPending, false);

  assert.equal(
    (await getData(`spaces/${SPACE_ID}/doses/dose-boundary-pending`)).status,
    "unconfirmed",
  );
  assert.equal(
    (await getData(`spaces/${SPACE_ID}/doses/dose-recent-pending`)).status,
    "pending",
  );
  const oldTaken = await getData(`spaces/${SPACE_ID}/doses/dose-old-taken`);
  assert.equal(oldTaken.status, "taken");
  assert.equal(oldTaken.confirmedByUid, ADMIN_UID);
  assert.ok(oldTaken.confirmedAt instanceof Timestamp);
  assert.equal(
    (await getData(`spaces/${SPACE_ID}/doses/dose-old-unconfirmed`)).status,
    "unconfirmed",
  );

  await runJob("markMissedDoses", "2026-01-10T12:00:00Z");
  assert.equal(
    (await getData(`spaces/${SPACE_ID}/doses/dose-old-pending`)).status,
    "unconfirmed",
  );
  assert.equal(
    (await getData(`spaces/${SPACE_ID}/doses/dose-recent-pending`)).status,
    "pending",
  );
});

test("a dose marked unconfirmed by markMissedDoses can no longer be confirmed as taken", async () => {
  await seedSpace();
  const now = at("2026-01-10T12:00:00Z");
  const token = await createUserAndToken({
    uid: ADMIN_UID,
    email: "admin@example.test",
  });
  await db.doc(`spaces/${SPACE_ID}/members/${ADMIN_UID}`).set({
    role: "admin",
    status: "active",
    displayName: "Fictional Admin",
    joinedAt: now,
  });
  await seedDose({
    doseId: "dose-old-pending",
    scheduledAt: at("2026-01-10T09:00:00Z"),
  });

  await runJob("markMissedDoses", "2026-01-10T12:00:00Z");
  assert.equal(
    (await getData(`spaces/${SPACE_ID}/doses/dose-old-pending`)).status,
    "unconfirmed",
  );

  const response = await callFunction(
    "confirmDose",
    { spaceId: SPACE_ID, doseId: "dose-old-pending" },
    token,
  );
  const error = errorOf(response);
  assert.ok(error, JSON.stringify(response.body));
  assert.equal(error.status, "FAILED_PRECONDITION");
  assert.equal(
    (await getData(`spaces/${SPACE_ID}/doses/dose-old-pending`)).status,
    "unconfirmed",
  );
});
