import test, { after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { serverTimestamp, Timestamp } from "firebase/firestore";
import {
  testEnv,
  resetFirestore,
  dbFor,
  assertFails,
  assertSucceeds,
  doc,
  getDoc,
  getDocs,
  collection,
  setDoc,
  updateDoc,
  deleteDoc,
  FIXED_TIME,
  MEDICATION_ID,
  makeMedication,
} from "./helpers.mjs";

const MEDICATIONS_PATH = "spaces/space-a/medications";

beforeEach(async () => {
  await resetFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

function medicationForCreate(overrides = {}) {
  return {
    ...makeMedication(),
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...overrides,
  };
}

function medicationForUpdate(overrides = {}) {
  return {
    ...makeMedication(),
    createdAt: FIXED_TIME,
    updatedAt: serverTimestamp(),
    ...overrides,
  };
}

function withoutKey(value, key) {
  const copy = { ...value };
  delete copy[key];
  return copy;
}

function withSchedule(mutate) {
  const data = medicationForCreate();
  const schedules = data.schedules.map((schedule) => ({ ...schedule }));
  const first = { ...schedules[0] };
  mutate(first);
  schedules[0] = first;
  data.schedules = schedules;
  return data;
}

function assertWriteFails(promise, label) {
  return assertFails(promise).catch((error) => {
    throw new Error(`${label}: ${error.message}`);
  });
}

test("active members can read and list medications; others cannot", async () => {
  for (const role of ["admin", "caregiver", "care_recipient"]) {
    await assertSucceeds(getDoc(doc(dbFor(role), `${MEDICATIONS_PATH}/${MEDICATION_ID}`)));
    const snapshot = await assertSucceeds(
      getDocs(collection(dbFor(role), MEDICATIONS_PATH)),
    );
    assert.equal(snapshot.size, 1, role);
  }

  for (const role of ["suspended", "removed", "outsider", "signed_out"]) {
    await assertFails(getDoc(doc(dbFor(role), `${MEDICATIONS_PATH}/${MEDICATION_ID}`)));
    await assertFails(getDocs(collection(dbFor(role), MEDICATIONS_PATH)));
  }
});

test("admin and caregiver can create valid medications, including minimal fields", async () => {
  const adminData = medicationForCreate();
  await assertSucceeds(
    setDoc(doc(dbFor("admin"), `${MEDICATIONS_PATH}/med-admin`), adminData),
  );
  const createdByAdmin = await assertSucceeds(
    getDoc(doc(dbFor("admin"), `${MEDICATIONS_PATH}/med-admin`)),
  );
  assert.equal(createdByAdmin.get("name"), "Fictional Example Tablet");
  assert.equal(createdByAdmin.get("createdByUid"), "u-admin");

  const minimal = medicationForCreate({
    createdByUid: "u-caregiver",
    caregiverUids: ["u-caregiver"],
    schedules: [
      {
        id: "sched-minimal",
        localTime: "00:00",
        recurrenceType: "daily",
        startDate: FIXED_TIME,
        active: false,
      },
    ],
  });
  delete minimal.instructions;
  delete minimal.startDate;
  delete minimal.endDate;
  delete minimal.photoPath;
  await assertSucceeds(
    setDoc(doc(dbFor("caregiver"), `${MEDICATIONS_PATH}/med-caregiver`), minimal),
  );
});

test("admin can create a medication with the maximum of 4 schedules", async () => {
  const schedules = Array.from({ length: 4 }, (_, index) => ({
    id: `sched-${index + 1}`,
    localTime: "08:00",
    recurrenceType: "daily",
    startDate: FIXED_TIME,
    active: true,
  }));
  await assertSucceeds(
    setDoc(
      doc(dbFor("admin"), `${MEDICATIONS_PATH}/med-max-schedules`),
      medicationForCreate({ schedules }),
    ),
  );
  const snapshot = await assertSucceeds(
    getDoc(doc(dbFor("admin"), `${MEDICATIONS_PATH}/med-max-schedules`)),
  );
  assert.equal(snapshot.get("schedules").length, 4);
});

test("admin can create a medication at both maximum caps (5 caregivers, 4 weekday schedules)", async () => {
  const extraCaregivers = ["u-caregiver-3", "u-caregiver-4", "u-caregiver-5"];
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    for (const uid of extraCaregivers) {
      await setDoc(doc(db, `spaces/space-a/members/${uid}`), {
        role: "caregiver",
        status: "active",
        displayName: `Fictional ${uid}`,
        joinedAt: FIXED_TIME,
      });
    }
  });

  const endDate = Timestamp.fromDate(new Date("2026-02-01T10:00:00Z"));
  const schedules = Array.from({ length: 4 }, (_, index) => ({
    id: `sched-max-${index + 1}`,
    localTime: "08:00",
    recurrenceType: "weekdays",
    weekdays: [1, 2, 3, 4, 5],
    startDate: FIXED_TIME,
    endDate,
    active: true,
  }));
  const data = medicationForCreate({
    caregiverUids: ["u-admin", "u-caregiver", ...extraCaregivers],
    schedules,
  });
  await assertSucceeds(
    setDoc(doc(dbFor("admin"), `${MEDICATIONS_PATH}/med-max-all`), data),
  );
  const snapshot = await assertSucceeds(
    getDoc(doc(dbFor("admin"), `${MEDICATIONS_PATH}/med-max-all`)),
  );
  assert.equal(snapshot.get("caregiverUids").length, 5);
  assert.equal(snapshot.get("schedules").length, 4);
});

test("non-managers cannot create medications", async () => {
  const forbidden = [
    ["care_recipient", "u-recipient"],
    ["suspended", "u-suspended"],
    ["removed", "u-removed"],
    ["outsider", "u-outsider"],
    ["signed_out", "u-outsider"],
  ];
  for (const [role, uid] of forbidden) {
    await assertFails(
      setDoc(
        doc(dbFor(role), `${MEDICATIONS_PATH}/med-${role}`),
        medicationForCreate({ createdByUid: uid }),
      ),
    );
  }
});

test("admin and caregiver can update a medication; non-managers cannot", async () => {
  const adminUpdate = medicationForUpdate({
    name: "Fictional Renamed Tablet",
    status: "paused",
  });
  await assertSucceeds(
    setDoc(doc(dbFor("admin"), `${MEDICATIONS_PATH}/${MEDICATION_ID}`), adminUpdate),
  );
  const afterAdmin = await assertSucceeds(
    getDoc(doc(dbFor("admin"), `${MEDICATIONS_PATH}/${MEDICATION_ID}`)),
  );
  assert.equal(afterAdmin.get("name"), "Fictional Renamed Tablet");
  assert.equal(afterAdmin.get("status"), "paused");

  const caregiverUpdate = medicationForUpdate({
    name: "Fictional Caregiver Tablet",
    endDate: Timestamp.fromDate(new Date("2026-02-15T10:00:00Z")),
  });
  await assertSucceeds(
    setDoc(
      doc(dbFor("caregiver"), `${MEDICATIONS_PATH}/${MEDICATION_ID}`),
      caregiverUpdate,
    ),
  );

  for (const role of [
    "care_recipient",
    "suspended",
    "removed",
    "outsider",
    "signed_out",
  ]) {
    await assertFails(
      setDoc(
        doc(dbFor(role), `${MEDICATIONS_PATH}/${MEDICATION_ID}`),
        medicationForUpdate(),
      ),
    );
  }
});

test("createdByUid and createdAt are immutable on update", async () => {
  const db = dbFor("admin");

  await assertFails(
    setDoc(
      doc(db, `${MEDICATIONS_PATH}/${MEDICATION_ID}`),
      medicationForUpdate({ createdByUid: "u-caregiver" }),
    ),
  );
  await assertFails(
    setDoc(
      doc(db, `${MEDICATIONS_PATH}/${MEDICATION_ID}`),
      medicationForUpdate({
        createdAt: Timestamp.fromDate(new Date("2026-01-02T10:00:00Z")),
      }),
    ),
  );
  await assertFails(
    setDoc(
      doc(db, `${MEDICATIONS_PATH}/${MEDICATION_ID}`),
      medicationForUpdate({ updatedAt: FIXED_TIME }),
    ),
  );
});

test("deleting a medication is always denied", async () => {
  for (const role of ["admin", "caregiver", "care_recipient", "outsider"]) {
    await assertFails(
      deleteDoc(doc(dbFor(role), `${MEDICATIONS_PATH}/${MEDICATION_ID}`)),
    );
  }
});

test("invalid medication fields are rejected", async () => {
  const longBase = "a".repeat(121);
  const validSchedule = {
    id: "sched-1",
    localTime: "08:00",
    recurrenceType: "daily",
    startDate: FIXED_TIME,
    active: true,
  };
  const fiveSchedules = Array.from({ length: 5 }, (_, index) => ({
    ...validSchedule,
    id: `sched-${index + 1}`,
  }));

  const cases = [
    ["missing recipientId", withoutKey(medicationForCreate(), "recipientId")],
    ["missing name", withoutKey(medicationForCreate(), "name")],
    [
      "missing prescribedDosage",
      withoutKey(medicationForCreate(), "prescribedDosage"),
    ],
    ["missing status", withoutKey(medicationForCreate(), "status")],
    [
      "missing caregiverUids",
      withoutKey(medicationForCreate(), "caregiverUids"),
    ],
    ["missing schedules", withoutKey(medicationForCreate(), "schedules")],
    [
      "missing createdByUid",
      withoutKey(medicationForCreate(), "createdByUid"),
    ],
    ["missing createdAt", withoutKey(medicationForCreate(), "createdAt")],
    ["missing updatedAt", withoutKey(medicationForCreate(), "updatedAt")],
    ["extra field", medicationForCreate({ extra: "no" })],
    ["recipientId invalid format", medicationForCreate({ recipientId: "rec/a" })],
    ["recipientId missing recipient", medicationForCreate({ recipientId: "rec-missing" })],
    ["recipientId wrong type", medicationForCreate({ recipientId: 42 })],
    ["name empty", medicationForCreate({ name: "" })],
    ["name whitespace", medicationForCreate({ name: "   " })],
    ["name too long", medicationForCreate({ name: longBase })],
    ["prescribedDosage empty", medicationForCreate({ prescribedDosage: "" })],
    ["prescribedDosage too long", medicationForCreate({ prescribedDosage: longBase })],
    ["instructions empty", medicationForCreate({ instructions: "" })],
    [
      "instructions too long",
      medicationForCreate({ instructions: "a".repeat(501) }),
    ],
    ["instructions wrong type", medicationForCreate({ instructions: 5 })],
    ["startDate wrong type", medicationForCreate({ startDate: "2026-01-01" })],
    ["endDate wrong type", medicationForCreate({ endDate: "2026-02-01" })],
    [
      "endDate before startDate",
      medicationForCreate({
        startDate: Timestamp.fromDate(new Date("2026-02-01T10:00:00Z")),
        endDate: FIXED_TIME,
      }),
    ],
    [
      "photoPath other space",
      medicationForCreate({ photoPath: "spaces/space-b/photos/photo-1" }),
    ],
    [
      "photoPath missing file",
      medicationForCreate({ photoPath: "spaces/space-a/photos/" }),
    ],
    [
      "photoPath traversal",
      medicationForCreate({ photoPath: "spaces/space-a/photos/../other" }),
    ],
    ["photoPath wrong type", medicationForCreate({ photoPath: 5 })],
    ["invalid status", medicationForCreate({ status: "inactive" })],
    ["caregiverUids not list", medicationForCreate({ caregiverUids: "u-admin" })],
    ["caregiverUids empty", medicationForCreate({ caregiverUids: [] })],
    [
      "caregiverUids duplicate",
      medicationForCreate({ caregiverUids: ["u-admin", "u-admin"] }),
    ],
    ["caregiverUids non-string", medicationForCreate({ caregiverUids: [1] })],
    [
      "caregiverUids outsider",
      medicationForCreate({ caregiverUids: ["u-admin", "u-outsider"] }),
    ],
    [
      "caregiverUids suspended",
      medicationForCreate({ caregiverUids: ["u-admin", "u-suspended"] }),
    ],
    [
      "caregiverUids removed",
      medicationForCreate({ caregiverUids: ["u-admin", "u-removed"] }),
    ],
    [
      "caregiverUids care recipient",
      medicationForCreate({ caregiverUids: ["u-admin", "u-recipient"] }),
    ],
    [
      "caregiverUids non-member",
      medicationForCreate({ caregiverUids: ["u-admin", "u-ghost"] }),
    ],
    [
      "caregiverUids too many",
      medicationForCreate({
        caregiverUids: [
          "u-admin",
          "u-admin",
          "u-admin",
          "u-admin",
          "u-admin",
          "u-admin",
        ],
      }),
    ],
    ["schedules not list", medicationForCreate({ schedules: "sched-1" })],
    ["schedules empty", medicationForCreate({ schedules: [] })],
    ["schedules too many", medicationForCreate({ schedules: fiveSchedules })],
    ["schedule not map", medicationForCreate({ schedules: ["sched"] })],
    [
      "schedule missing id",
      medicationForCreate({ schedules: [withoutKey(validSchedule, "id")] }),
    ],
    [
      "schedule missing localTime",
      medicationForCreate({ schedules: [withoutKey(validSchedule, "localTime")] }),
    ],
    [
      "schedule missing recurrenceType",
      medicationForCreate({
        schedules: [withoutKey(validSchedule, "recurrenceType")],
      }),
    ],
    [
      "schedule missing startDate",
      medicationForCreate({ schedules: [withoutKey(validSchedule, "startDate")] }),
    ],
    [
      "schedule missing active",
      medicationForCreate({ schedules: [withoutKey(validSchedule, "active")] }),
    ],
    [
      "schedule extra field",
      medicationForCreate({ schedules: [{ ...validSchedule, extra: true }] }),
    ],
    [
      "schedule invalid localTime 24:00",
      medicationForCreate({
        schedules: [{ ...validSchedule, localTime: "24:00" }],
      }),
    ],
    [
      "schedule invalid localTime 8:00",
      medicationForCreate({
        schedules: [{ ...validSchedule, localTime: "8:00" }],
      }),
    ],
    [
      "schedule invalid localTime 08:60",
      medicationForCreate({
        schedules: [{ ...validSchedule, localTime: "08:60" }],
      }),
    ],
    [
      "schedule invalid localTime type",
      medicationForCreate({ schedules: [{ ...validSchedule, localTime: 800 }] }),
    ],
    [
      "schedule invalid recurrenceType",
      medicationForCreate({
        schedules: [{ ...validSchedule, recurrenceType: "weekly" }],
      }),
    ],
    [
      "daily schedule with weekdays",
      medicationForCreate({
        schedules: [{ ...validSchedule, weekdays: [1] }],
      }),
    ],
    [
      "weekdays schedule without weekdays",
      medicationForCreate({
        schedules: [{ ...validSchedule, recurrenceType: "weekdays" }],
      }),
    ],
    [
      "weekdays empty",
      medicationForCreate({
        schedules: [
          { ...validSchedule, recurrenceType: "weekdays", weekdays: [] },
        ],
      }),
    ],
    [
      "weekdays duplicate",
      medicationForCreate({
        schedules: [
          { ...validSchedule, recurrenceType: "weekdays", weekdays: [1, 1] },
        ],
      }),
    ],
    [
      "weekdays out of range",
      medicationForCreate({
        schedules: [
          { ...validSchedule, recurrenceType: "weekdays", weekdays: [0] },
        ],
      }),
    ],
    [
      "weekdays non-int",
      medicationForCreate({
        schedules: [
          { ...validSchedule, recurrenceType: "weekdays", weekdays: ["1"] },
        ],
      }),
    ],
    [
      "schedule startDate wrong type",
      medicationForCreate({
        schedules: [{ ...validSchedule, startDate: "2026-01-01" }],
      }),
    ],
    [
      "schedule active wrong type",
      medicationForCreate({ schedules: [{ ...validSchedule, active: "yes" }] }),
    ],
    [
      "schedule endDate before startDate",
      medicationForCreate({
        schedules: [
          {
            ...validSchedule,
            endDate: Timestamp.fromDate(new Date("2025-12-31T10:00:00Z")),
          },
        ],
      }),
    ],
    [
      "schedule endDate wrong type",
      medicationForCreate({
        schedules: [{ ...validSchedule, endDate: "2026-02-01" }],
      }),
    ],
    [
      "second schedule invalid",
      medicationForCreate({
        schedules: [
          validSchedule,
          { ...validSchedule, id: "sched-2", localTime: "25:00" },
        ],
      }),
    ],
    [
      "fourth schedule invalid",
      medicationForCreate({
        schedules: [
          validSchedule,
          { ...validSchedule, id: "sched-2" },
          { ...validSchedule, id: "sched-3" },
          { ...validSchedule, id: "sched-4", active: "yes" },
        ],
      }),
    ],
    ["createdAt not server time", medicationForCreate({ createdAt: FIXED_TIME })],
    ["updatedAt not server time", medicationForCreate({ updatedAt: FIXED_TIME })],
    [
      "createdAt wrong type",
      medicationForCreate({ createdAt: "2026-01-01" }),
    ],
    [
      "updatedAt wrong type",
      medicationForCreate({ updatedAt: "2026-01-01" }),
    ],
    [
      "createdByUid not caller",
      medicationForCreate({ createdByUid: "u-caregiver" }),
    ],
  ];

  let index = 0;
  for (const [label, data] of cases) {
    const path = `${MEDICATIONS_PATH}/med-invalid-${index++}`;
    await assertWriteFails(setDoc(doc(dbFor("admin"), path), data), label);
  }
});

test("invalid updates are rejected, including invalid embedded schedules", async () => {
  const db = dbFor("admin");

  await assertFails(
    setDoc(
      doc(db, `${MEDICATIONS_PATH}/${MEDICATION_ID}`),
      medicationForUpdate({ extra: "no" }),
    ),
  );
  await assertFails(
    updateDoc(doc(db, `${MEDICATIONS_PATH}/${MEDICATION_ID}`), {
      status: "paused",
    }),
  );
  await assertFails(
    setDoc(
      doc(db, `${MEDICATIONS_PATH}/${MEDICATION_ID}`),
      withSchedule((schedule) => {
        schedule.localTime = "25:00";
      }),
    ),
  );
});
