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
  TASK_ID,
  makeTask,
} from "./helpers.mjs";

const TASKS_PATH = "spaces/space-a/tasks";

beforeEach(async () => {
  await resetFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

function taskForCreate(overrides = {}) {
  return {
    ...makeTask(),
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

test("admin and caregiver can read and list tasks; others cannot", async () => {
  for (const role of ["admin", "caregiver"]) {
    const db = dbFor(role);
    const task = await assertSucceeds(
      getDoc(doc(db, `${TASKS_PATH}/${TASK_ID}`)),
    );
    assert.equal(task.get("title"), "Fictional family task");
    const list = await assertSucceeds(getDocs(collection(db, TASKS_PATH)));
    assert.equal(list.size, 1);
  }

  for (const role of [
    "care_recipient",
    "suspended",
    "removed",
    "outsider",
    "signed_out",
  ]) {
    const db = dbFor(role);
    await assertFails(getDoc(doc(db, `${TASKS_PATH}/${TASK_ID}`)));
    await assertFails(getDocs(collection(db, TASKS_PATH)));
  }

  await assertFails(
    getDoc(doc(dbFor("admin"), `spaces/space-b/tasks/${TASK_ID}`)),
  );
  await assertFails(getDocs(collection(dbFor("admin"), "spaces/space-b/tasks")));
});

test("admin and caregiver see the same realtime task list", async () => {
  const waitForTasks = (role, expectedSize) => {
    const db = dbFor(role);
    return new Promise((resolve, reject) => {
      let timer;
      const unsubscribe = onSnapshot(
        collection(db, TASKS_PATH),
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
        reject(new Error(`${role} never saw ${expectedSize} tasks`));
      }, 5000);
    });
  };

  const adminTasks = waitForTasks("admin", 2);
  const caregiverTasks = waitForTasks("caregiver", 2);
  await assertSucceeds(
    setDoc(
      doc(dbFor("admin"), `${TASKS_PATH}/task-realtime`),
      taskForCreate({ title: "Realtime fictional task" }),
    ),
  );

  const [adminIds, caregiverIds] = await Promise.all([
    adminTasks,
    caregiverTasks,
  ]);
  assert.deepEqual(adminIds, [TASK_ID, "task-realtime"]);
  assert.deepEqual(caregiverIds, adminIds);
});

test("admin and caregiver can create valid tasks, including minimal fields", async () => {
  const adminTask = taskForCreate({
    title: "Pick up fictional prescription",
    description: "Fictional note for the pharmacy visit.",
    recipientId: "rec-a",
    dueAt: Timestamp.fromDate(new Date("2026-01-03T23:59:00Z")),
  });
  await assertSucceeds(
    setDoc(doc(dbFor("admin"), `${TASKS_PATH}/task-admin`), adminTask),
  );
  const createdByAdmin = await assertSucceeds(
    getDoc(doc(dbFor("admin"), `${TASKS_PATH}/task-admin`)),
  );
  assert.equal(createdByAdmin.get("createdByUid"), "u-admin");
  assert.equal(createdByAdmin.get("assignedToUid"), "u-caregiver");

  const minimal = taskForCreate({
    title: "Call the fictional clinic",
    createdByUid: "u-caregiver",
  });
  delete minimal.assignedToUid;
  delete minimal.dueAt;
  await assertSucceeds(
    setDoc(doc(dbFor("caregiver"), `${TASKS_PATH}/task-caregiver`), minimal),
  );

  // An appointment link is allowed only when the appointment exists in this
  // space. Appointments are created by the Admin SDK in their own task.
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await db.doc("spaces/space-a/appointments/appt-a").set({
      title: "Fictional appointment",
      createdAt: FIXED_TIME,
    });
  });
  const withAppointment = taskForCreate({
    title: "Bring fictional paperwork",
    createdByUid: "u-caregiver",
    appointmentId: "appt-a",
  });
  await assertSucceeds(
    setDoc(
      doc(dbFor("caregiver"), `${TASKS_PATH}/task-appointment`),
      withAppointment,
    ),
  );
});

test("task creation rejects invalid roles, fields, and ownership", async () => {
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
        doc(dbFor(role), `${TASKS_PATH}/task-${role}`),
        taskForCreate(),
      ),
      `role ${role}`,
    );
  }

  const adminDb = dbFor("admin");
  const invalidCases = [
    ["empty title", taskForCreate({ title: "   " })],
    ["title too long", taskForCreate({ title: "a".repeat(121) })],
    [
      "description too long",
      taskForCreate({ description: "a".repeat(501) }),
    ],
    ["description not string", taskForCreate({ description: 42 })],
    ["status unknown", taskForCreate({ status: "pending" })],
    ["extra field", taskForCreate({ priority: "high" })],
    ["createdBy mismatch", taskForCreate({ createdByUid: "u-caregiver" })],
    ["client createdAt", taskForCreate({ createdAt: FIXED_TIME })],
    ["client updatedAt", taskForCreate({ updatedAt: FIXED_TIME })],
    ["dueAt wrong type", taskForCreate({ dueAt: "2026-01-02" })],
    ["assignedTo missing", taskForCreate({ assignedToUid: "u-missing" })],
    ["assignedTo outsider", taskForCreate({ assignedToUid: "u-outsider" })],
    ["assignedTo suspended", taskForCreate({ assignedToUid: "u-suspended" })],
    ["assignedTo bad id", taskForCreate({ assignedToUid: "not an id!" })],
    ["recipient missing", taskForCreate({ recipientId: "rec-missing" })],
    ["recipient bad id", taskForCreate({ recipientId: "not an id!" })],
    ["appointment missing", taskForCreate({ appointmentId: "appt-missing" })],
    [
      "done without completion",
      taskForCreate({ status: "done", createdByUid: "u-admin" }),
    ],
    [
      "done with wrong completer",
      taskForCreate({
        status: "done",
        createdByUid: "u-admin",
        completedByUid: "u-caregiver",
        completedAt: serverTimestamp(),
      }),
    ],
    [
      "done with client time",
      taskForCreate({
        status: "done",
        createdByUid: "u-admin",
        completedByUid: "u-admin",
        completedAt: FIXED_TIME,
      }),
    ],
    [
      "open with completion fields",
      taskForCreate({
        completedByUid: "u-admin",
        completedAt: serverTimestamp(),
      }),
    ],
  ];

  for (const [label, data] of invalidCases) {
    await assertWriteFails(
      setDoc(
        doc(adminDb, `${TASKS_PATH}/task-invalid-${label.replace(/\W+/g, "-")}`),
        data,
      ),
      label,
    );
  }
});

test("completing a task requires the caller and server time", async () => {
  const adminDb = dbFor("admin");
  const taskPath = `${TASKS_PATH}/${TASK_ID}`;

  await assertSucceeds(
    updateDoc(doc(adminDb, taskPath), {
      status: "done",
      completedByUid: "u-admin",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  const completed = await assertSucceeds(getDoc(doc(adminDb, taskPath)));
  assert.equal(completed.get("status"), "done");
  assert.equal(completed.get("completedByUid"), "u-admin");
  assert.ok(completed.get("completedAt") instanceof Timestamp);

  await resetFirestore();
  const caregiverDb = dbFor("caregiver");
  await assertWriteFails(
    updateDoc(doc(caregiverDb, taskPath), {
      status: "done",
      completedByUid: "u-admin",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
    "completed by another user",
  );
  await assertWriteFails(
    updateDoc(doc(caregiverDb, taskPath), {
      status: "done",
      completedByUid: "u-caregiver",
      completedAt: FIXED_TIME,
      updatedAt: serverTimestamp(),
    }),
    "client completedAt",
  );
  await assertWriteFails(
    updateDoc(doc(caregiverDb, taskPath), {
      status: "done",
      completedByUid: "u-caregiver",
      updatedAt: serverTimestamp(),
    }),
    "missing completedAt",
  );
  await assertWriteFails(
    updateDoc(doc(caregiverDb, taskPath), {
      status: "done",
      completedByUid: "u-caregiver",
      completedAt: serverTimestamp(),
      updatedAt: FIXED_TIME,
    }),
    "client updatedAt",
  );

  await assertSucceeds(
    updateDoc(doc(caregiverDb, taskPath), {
      status: "done",
      completedByUid: "u-caregiver",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
});

test("reopening clears completion fields and other statuses cannot keep them", async () => {
  const adminDb = dbFor("admin");
  const taskPath = `${TASKS_PATH}/${TASK_ID}`;

  await assertSucceeds(
    updateDoc(doc(adminDb, taskPath), {
      status: "done",
      completedByUid: "u-admin",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );

  await assertWriteFails(
    updateDoc(doc(adminDb, taskPath), {
      status: "open",
      updatedAt: serverTimestamp(),
    }),
    "reopen without clearing completion",
  );
  await assertWriteFails(
    updateDoc(doc(adminDb, taskPath), {
      status: "cancelled",
      completedByUid: "u-admin",
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
    "cancelled with completion",
  );

  await assertSucceeds(
    updateDoc(doc(adminDb, taskPath), {
      status: "open",
      completedByUid: deleteField(),
      completedAt: deleteField(),
      updatedAt: serverTimestamp(),
    }),
  );
  const reopened = await assertSucceeds(getDoc(doc(adminDb, taskPath)));
  assert.equal(reopened.get("status"), "open");
  assert.equal(reopened.get("completedByUid"), undefined);
  assert.equal(reopened.get("completedAt"), undefined);

  await assertSucceeds(
    updateDoc(doc(adminDb, taskPath), {
      status: "cancelled",
      updatedAt: serverTimestamp(),
    }),
  );
  const cancelled = await assertSucceeds(getDoc(doc(adminDb, taskPath)));
  assert.equal(cancelled.get("status"), "cancelled");
});

test("task updates preserve creation fields and validate the whole document", async () => {
  const adminDb = dbFor("admin");
  const taskPath = `${TASKS_PATH}/${TASK_ID}`;

  await assertSucceeds(
    updateDoc(doc(adminDb, taskPath), {
      title: "Updated fictional task",
      updatedAt: serverTimestamp(),
    }),
  );

  for (const [label, data] of [
    ["createdByUid change", { createdByUid: "u-caregiver", updatedAt: serverTimestamp() }],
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
    [
      "assignee outside space",
      { assignedToUid: "u-outsider", updatedAt: serverTimestamp() },
    ],
  ]) {
    await assertWriteFails(
      updateDoc(doc(adminDb, taskPath), data),
      label,
    );
  }

  await assertWriteFails(
    updateDoc(doc(adminDb, taskPath), {
      title: withoutKey(taskForCreate(), "createdAt").title,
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
    await assertFails(deleteDoc(doc(db, `${TASKS_PATH}/${TASK_ID}`)));
  }

  await assertSucceeds(
    setDoc(
      doc(dbFor("outsider"), "spaces/space-b/tasks/task-b"),
      taskForCreate({ createdByUid: "u-outsider", assignedToUid: "u-outsider" }),
    ),
  );
  await assertSucceeds(
    updateDoc(doc(dbFor("outsider"), "spaces/space-b/tasks/task-b"), {
      title: "Updated in space B",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    setDoc(
      doc(dbFor("admin"), "spaces/space-b/tasks/task-intruder"),
      taskForCreate({ createdByUid: "u-admin" }),
    ),
  );
  await assertFails(
    updateDoc(doc(dbFor("admin"), "spaces/space-b/tasks/task-b"), {
      title: "Intruder",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    deleteDoc(doc(dbFor("admin"), "spaces/space-b/tasks/task-b")),
  );
});
