import test, { after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import {
  deleteField,
  onSnapshot,
  serverTimestamp,
  Timestamp,
} from "firebase/firestore";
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
  APPOINTMENT_ID,
  makeAppointment,
} from "./helpers.mjs";

const APPOINTMENTS_PATH = "spaces/space-a/appointments";

beforeEach(async () => {
  await resetFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

function appointmentForCreate(overrides = {}) {
  return {
    ...makeAppointment(),
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...overrides,
  };
}

function withoutKey(value, key) {
  const copy = { ...value };
  delete copy[key];
  return copy;
}

function assertWriteFails(promise, label) {
  return assertFails(promise).catch((error) => {
    throw new Error(`${label}: ${error.message}`);
  });
}

test("all active members can read and list appointments; others cannot", async () => {
  for (const role of ["admin", "caregiver", "care_recipient"]) {
    const db = dbFor(role);
    const appointment = await assertSucceeds(
      getDoc(doc(db, `${APPOINTMENTS_PATH}/${APPOINTMENT_ID}`)),
    );
    assert.equal(appointment.get("title"), "Fictional appointment");
    assert.equal(appointment.get("status"), "scheduled");
    const list = await assertSucceeds(
      getDocs(collection(db, APPOINTMENTS_PATH)),
    );
    assert.equal(list.size, 1);
  }

  for (const role of ["suspended", "removed", "outsider", "signed_out"]) {
    const db = dbFor(role);
    await assertFails(getDoc(doc(db, `${APPOINTMENTS_PATH}/${APPOINTMENT_ID}`)));
    await assertFails(getDocs(collection(db, APPOINTMENTS_PATH)));
  }

  await assertFails(
    getDoc(
      doc(dbFor("admin"), `spaces/space-b/appointments/${APPOINTMENT_ID}`),
    ),
  );
  await assertFails(
    getDocs(collection(dbFor("admin"), "spaces/space-b/appointments")),
  );
});

test("admin and caregiver see the same realtime appointment list", async () => {
  const waitForAppointments = (role, expectedSize) => {
    const db = dbFor(role);
    return new Promise((resolve, reject) => {
      let timer;
      const unsubscribe = onSnapshot(
        collection(db, APPOINTMENTS_PATH),
        (snapshot) => {
          if (snapshot.size < expectedSize) {
            return;
          }
          clearTimeout(timer);
          const ids = snapshot.docs.map((item) => item.id).sort();
          unsubscribe();
          resolve(ids);
        },
        (error) => {
          clearTimeout(timer);
          unsubscribe();
          reject(error);
        },
      );
      timer = setTimeout(() => {
        unsubscribe();
        reject(new Error(`${role} never saw ${expectedSize} appointments`));
      }, 5000);
    });
  };

  const adminAppointments = waitForAppointments("admin", 2);
  const caregiverAppointments = waitForAppointments("caregiver", 2);
  await assertSucceeds(
    setDoc(
      doc(dbFor("admin"), `${APPOINTMENTS_PATH}/appt-realtime`),
      appointmentForCreate({ title: "Realtime fictional appointment" }),
    ),
  );

  const [adminIds, caregiverIds] = await Promise.all([
    adminAppointments,
    caregiverAppointments,
  ]);
  assert.deepEqual(adminIds, [APPOINTMENT_ID, "appt-realtime"]);
  assert.deepEqual(caregiverIds, adminIds);
});

test("admin and caregiver can create valid scheduled appointments, including minimal fields", async () => {
  const adminAppointment = appointmentForCreate({
    title: "Fictional cardiology visit",
    clinicianName: "Dr. Fictional",
    location: "Fictional Clinic",
    notes: "Bring the fictional prescription list.",
  });
  await assertSucceeds(
    setDoc(
      doc(dbFor("admin"), `${APPOINTMENTS_PATH}/appt-admin`),
      adminAppointment,
    ),
  );
  const createdByAdmin = await assertSucceeds(
    getDoc(doc(dbFor("admin"), `${APPOINTMENTS_PATH}/appt-admin`)),
  );
  assert.equal(createdByAdmin.get("createdByUid"), "u-admin");
  assert.equal(createdByAdmin.get("status"), "scheduled");

  const minimal = withoutKey(
    withoutKey(
      withoutKey(
        appointmentForCreate({
          title: "  Call the fictional clinic  ",
          createdByUid: "u-caregiver",
          caregiverUids: ["u-caregiver"],
        }),
        "clinicianName",
      ),
      "location",
    ),
    "notes",
  );
  await assertSucceeds(
    setDoc(doc(dbFor("caregiver"), `${APPOINTMENTS_PATH}/appt-caregiver`), minimal),
  );
});

test("a past startsAt stays scheduled; completion is explicit", async () => {
  const pastAppointment = appointmentForCreate({
    title: "Fictional past-date visit",
    startsAt: Timestamp.fromDate(new Date("2025-12-01T09:00:00Z")),
  });
  await assertSucceeds(
    setDoc(
      doc(dbFor("admin"), `${APPOINTMENTS_PATH}/appt-past`),
      pastAppointment,
    ),
  );

  const stored = await assertSucceeds(
    getDoc(doc(dbFor("admin"), `${APPOINTMENTS_PATH}/appt-past`)),
  );
  assert.equal(stored.get("status"), "scheduled");
  assert.equal(stored.get("completedAt"), undefined);
  assert.equal(stored.get("completedByUid"), undefined);
});

test("appointment creation rejects invalid roles, fields, and ownership", async () => {
  const deniedRoles = [
    "care_recipient",
    "suspended",
    "removed",
    "outsider",
    "signed_out",
  ];
  for (const role of deniedRoles) {
    await assertWriteFails(
      setDoc(
        doc(dbFor(role), `${APPOINTMENTS_PATH}/appt-${role}`),
        appointmentForCreate(),
      ),
      `role ${role}`,
    );
  }

  const adminDb = dbFor("admin");
  const completedAtCreate = appointmentForCreate({
    status: "completed",
    completedByUid: "u-admin",
    completedAt: serverTimestamp(),
  });
  const invalidCases = [
    ["empty title", appointmentForCreate({ title: "   " })],
    ["title too long", appointmentForCreate({ title: "a".repeat(121) })],
    ["empty clinician", appointmentForCreate({ clinicianName: " " })],
    [
      "clinician too long",
      appointmentForCreate({ clinicianName: "a".repeat(121) }),
    ],
    ["empty location", appointmentForCreate({ location: " " })],
    ["location too long", appointmentForCreate({ location: "a".repeat(201) })],
    ["empty notes", appointmentForCreate({ notes: " " })],
    ["notes too long", appointmentForCreate({ notes: "a".repeat(1001) })],
    ["clinician not string", appointmentForCreate({ clinicianName: 42 })],
    ["startsAt not timestamp", appointmentForCreate({ startsAt: "2026-01-03" })],
    ["timeZone missing", withoutKey(appointmentForCreate(), "timeZone")],
    ["timeZone invalid", appointmentForCreate({ timeZone: "not a time zone" })],
    ["timeZone too long", appointmentForCreate({ timeZone: "a".repeat(65) })],
    [
      "caregivers empty",
      appointmentForCreate({ caregiverUids: [] }),
    ],
    [
      "caregivers too many",
      appointmentForCreate({
        caregiverUids: [
          "u-admin",
          "u-admin",
          "u-admin",
          "u-caregiver",
          "u-caregiver",
          "u-caregiver",
        ],
      }),
    ],
    [
      "caregiver outsider",
      appointmentForCreate({ caregiverUids: ["u-outsider"] }),
    ],
    [
      "caregiver suspended",
      appointmentForCreate({ caregiverUids: ["u-suspended"] }),
    ],
    [
      "caregiver care recipient",
      appointmentForCreate({ caregiverUids: ["u-recipient"] }),
    ],
    [
      "caregiver duplicate",
      appointmentForCreate({ caregiverUids: ["u-admin", "u-admin"] }),
    ],
    [
      "caregiver bad id",
      appointmentForCreate({ caregiverUids: ["not an id!"] }),
    ],
    ["status cancelled on create", appointmentForCreate({ status: "cancelled" })],
    ["status unknown", appointmentForCreate({ status: "pending" })],
    ["completed status on create", completedAtCreate],
    [
      "scheduled with completion fields",
      appointmentForCreate({
        completedByUid: "u-admin",
        completedAt: serverTimestamp(),
      }),
    ],
    ["extra field", appointmentForCreate({ category: "checkup" })],
    ["createdBy mismatch", appointmentForCreate({ createdByUid: "u-caregiver" })],
    ["client createdAt", appointmentForCreate({ createdAt: FIXED_TIME })],
    ["client updatedAt", appointmentForCreate({ updatedAt: FIXED_TIME })],
    ["recipient missing", appointmentForCreate({ recipientId: "rec-missing" })],
    ["recipient bad id", appointmentForCreate({ recipientId: "not an id!" })],
  ];

  for (const [label, data] of invalidCases) {
    await assertWriteFails(
      setDoc(
        doc(
          adminDb,
          `${APPOINTMENTS_PATH}/appt-invalid-${label.replace(/\W+/g, "-")}`,
        ),
        data,
      ),
      label,
    );
  }
});

test("completing an appointment requires the caller and server time", async () => {
  const adminDb = dbFor("admin");
  const appointmentPath = `${APPOINTMENTS_PATH}/${APPOINTMENT_ID}`;

  await assertSucceeds(
    updateDoc(doc(adminDb, appointmentPath), {
      status: "completed",
      completedByUid: "u-admin",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  const completed = await assertSucceeds(getDoc(doc(adminDb, appointmentPath)));
  assert.equal(completed.get("status"), "completed");
  assert.equal(completed.get("completedByUid"), "u-admin");
  assert.ok(completed.get("completedAt") instanceof Timestamp);

  await resetFirestore();
  const caregiverDb = dbFor("caregiver");
  await assertWriteFails(
    updateDoc(doc(caregiverDb, appointmentPath), {
      status: "completed",
      completedByUid: "u-admin",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
    "completed by another user",
  );
  await assertWriteFails(
    updateDoc(doc(caregiverDb, appointmentPath), {
      status: "completed",
      completedByUid: "u-caregiver",
      completedAt: FIXED_TIME,
      updatedAt: serverTimestamp(),
    }),
    "client completedAt",
  );
  await assertWriteFails(
    updateDoc(doc(caregiverDb, appointmentPath), {
      status: "completed",
      completedByUid: "u-caregiver",
      updatedAt: serverTimestamp(),
    }),
    "missing completedAt",
  );
  await assertWriteFails(
    updateDoc(doc(caregiverDb, appointmentPath), {
      status: "completed",
      updatedAt: serverTimestamp(),
    }),
    "missing completedByUid",
  );
  await assertWriteFails(
    updateDoc(doc(caregiverDb, appointmentPath), {
      status: "completed",
      completedByUid: "u-caregiver",
      completedAt: serverTimestamp(),
      updatedAt: FIXED_TIME,
    }),
    "client updatedAt",
  );

  await assertSucceeds(
    updateDoc(doc(caregiverDb, appointmentPath), {
      status: "completed",
      completedByUid: "u-caregiver",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
});

test("non-completed statuses cannot keep completion fields", async () => {
  const adminDb = dbFor("admin");
  const appointmentPath = `${APPOINTMENTS_PATH}/${APPOINTMENT_ID}`;

  await assertWriteFails(
    updateDoc(doc(adminDb, appointmentPath), {
      status: "scheduled",
      completedByUid: "u-admin",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
    "scheduled with completion",
  );
  await assertWriteFails(
    updateDoc(doc(adminDb, appointmentPath), {
      status: "cancelled",
      completedByUid: "u-admin",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
    "cancelled with completion",
  );

  await assertSucceeds(
    updateDoc(doc(adminDb, appointmentPath), {
      status: "cancelled",
      updatedAt: serverTimestamp(),
    }),
  );
  const cancelled = await assertSucceedGet(adminDb, appointmentPath);
  assert.equal(cancelled.get("status"), "cancelled");

  await assertSucceeds(
    updateDoc(doc(adminDb, appointmentPath), {
      status: "completed",
      completedByUid: "u-admin",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  await assertWriteFails(
    updateDoc(doc(adminDb, appointmentPath), {
      status: "scheduled",
      updatedAt: serverTimestamp(),
    }),
    "reopen without clearing completion",
  );
});

async function assertSucceedGet(db, path) {
  return assertSucceeds(getDoc(doc(db, path)));
}

test("appointment updates preserve creation fields and validate the whole document", async () => {
  const adminDb = dbFor("admin");
  const appointmentPath = `${APPOINTMENTS_PATH}/${APPOINTMENT_ID}`;

  await assertSucceeds(
    updateDoc(doc(adminDb, appointmentPath), {
      title: "Updated fictional appointment",
      updatedAt: serverTimestamp(),
    }),
  );

  for (const [label, data] of [
    [
      "createdByUid change",
      { createdByUid: "u-caregiver", updatedAt: serverTimestamp() },
    ],
    [
      "createdAt change",
      {
        createdAt: Timestamp.fromDate(new Date("2026-01-01T11:00:00Z")),
        updatedAt: serverTimestamp(),
      },
    ],
    ["empty title", { title: " ", updatedAt: serverTimestamp() }],
    ["extra field", { extra: true, updatedAt: serverTimestamp() }],
    ["bad status", { status: "unknown", updatedAt: serverTimestamp() }],
    ["client updatedAt", { title: "x", updatedAt: FIXED_TIME }],
    ["bad startsAt", { startsAt: "2026-01-03", updatedAt: serverTimestamp() }],
    ["bad timeZone", { timeZone: "not a time zone", updatedAt: serverTimestamp() }],
    [
      "caregiver outside space",
      { caregiverUids: ["u-outsider"], updatedAt: serverTimestamp() },
    ],
    [
      "recipient missing",
      { recipientId: "rec-missing", updatedAt: serverTimestamp() },
    ],
  ]) {
    await assertWriteFails(
      updateDoc(doc(adminDb, appointmentPath), data),
      label,
    );
  }

  await assertWriteFails(
    updateDoc(doc(adminDb, appointmentPath), {
      createdAt: deleteField(),
      updatedAt: serverTimestamp(),
    }),
    "delete createdAt",
  );
});

test("cross-space writes and deletes are denied for every role", async () => {
  for (const role of [
    "admin",
    "caregiver",
    "care_recipient",
    "suspended",
    "removed",
    "outsider",
    "signed_out",
  ]) {
    const db = dbFor(role);
    await assertFails(deleteDoc(doc(db, `${APPOINTMENTS_PATH}/${APPOINTMENT_ID}`)));
  }

  await assertSucceeds(
    setDoc(
      doc(dbFor("outsider"), "spaces/space-b/appointments/appt-b"),
      appointmentForCreate({
        recipientId: "rec-b",
        caregiverUids: ["u-outsider"],
        createdByUid: "u-outsider",
      }),
    ),
  );
  await assertSucceeds(
    updateDoc(doc(dbFor("outsider"), "spaces/space-b/appointments/appt-b"), {
      title: "Updated in space B",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    setDoc(
      doc(dbFor("admin"), "spaces/space-b/appointments/appt-intruder"),
      appointmentForCreate({ createdByUid: "u-admin" }),
    ),
  );
  await assertFails(
    updateDoc(doc(dbFor("admin"), "spaces/space-b/appointments/appt-b"), {
      title: "Intruder",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    deleteDoc(doc(dbFor("admin"), "spaces/space-b/appointments/appt-b")),
  );
});
