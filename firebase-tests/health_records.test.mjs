import test, { after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import {
  deleteField,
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
  HEALTH_RECORD_ID,
  MEMBERS,
} from "./helpers.mjs";

const RECORDS_PATH = "spaces/space-a/healthRecords";
const MAX_DOCUMENT_BYTES = 10 * 1024 * 1024;

beforeEach(async () => {
  await resetFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

function timestampNow(offsetMs = 0) {
  return Timestamp.fromDate(new Date(Date.now() + offsetMs));
}

function withoutKey(value, key) {
  const copy = { ...value };
  delete copy[key];
  return copy;
}

function createPayload(role = "admin", fieldOverrides = {}, fileOverrides = {}) {
  const member = MEMBERS[role] ?? { uid: "u-anon" };
  const fileId = `file-${role.replaceAll("_", "-")}`;
  const file = {
    fileId,
    storagePath: `spaces/space-a/files/${fileId}`,
    originalName: "fictional-scan.pdf",
    contentType: "application/pdf",
    sizeBytes: 1024,
    uploadedByUid: member.uid,
    uploadedAt: timestampNow(),
    ...fileOverrides,
  };
  return {
    recipientId: "rec-a",
    appointmentId: APPOINTMENT_ID,
    title: "Fictional document scan",
    category: "other",
    notes: "Fictional note for the record.",
    recordDate: FIXED_TIME,
    files: [file],
    createdByUid: member.uid,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...fieldOverrides,
  };
}

function assertWriteFails(promise, label) {
  return assertFails(promise).catch((error) => {
    throw new Error(`${label}: ${error.message}`);
  });
}

function withoutFileKey(payload, key) {
  const copy = { ...payload, files: [{ ...payload.files[0] }] };
  delete copy.files[0][key];
  return copy;
}

test("admin and caregiver can read, list, create, update, and delete health records; care_recipient cannot read them", async () => {
  for (const role of ["admin", "caregiver"]) {
    const db = dbFor(role);
    const record = await assertSucceeds(
      getDoc(doc(db, `${RECORDS_PATH}/${HEALTH_RECORD_ID}`)),
    );
    assert.equal(record.get("title"), "Fictional document scan");
    const list = await assertSucceeds(getDocs(collection(db, RECORDS_PATH)));
    assert.equal(list.size, 1);

    const createdId = `created-${role}`;
    await assertSucceeds(
      setDoc(doc(db, `${RECORDS_PATH}/${createdId}`), createPayload(role)),
    );
    const created = await assertSucceeds(
      getDoc(doc(db, `${RECORDS_PATH}/${createdId}`)),
    );
    assert.equal(
      created.get("createdByUid"),
      role === "admin" ? "u-admin" : "u-caregiver",
    );
    assert.ok(created.get("createdAt") instanceof Timestamp);

    await assertSucceeds(
      updateDoc(doc(db, `${RECORDS_PATH}/${createdId}`), {
        title: `Updated ${role} document`,
        updatedAt: serverTimestamp(),
      }),
    );
    await assertSucceeds(deleteDoc(doc(db, `${RECORDS_PATH}/${createdId}`)));
  }

  for (const role of [
    "care_recipient",
    "suspended",
    "removed",
    "outsider",
    "signed_out",
  ]) {
    const db = dbFor(role);
    await assertWriteFails(
      getDoc(doc(db, `${RECORDS_PATH}/${HEALTH_RECORD_ID}`)),
      `${role} read`,
    );
    await assertWriteFails(
      getDocs(collection(db, RECORDS_PATH)),
      `${role} list`,
    );
    await assertWriteFails(
      setDoc(
        doc(db, `${RECORDS_PATH}/attempt-${role}`),
        createPayload(role),
      ),
      `${role} create`,
    );
    await assertWriteFails(
      updateDoc(doc(db, `${RECORDS_PATH}/${HEALTH_RECORD_ID}`), {
        title: "Intruder",
        updatedAt: serverTimestamp(),
      }),
      `${role} update`,
    );
    await assertWriteFails(
      deleteDoc(doc(db, `${RECORDS_PATH}/${HEALTH_RECORD_ID}`)),
      `${role} delete`,
    );
  }
});

test("another space cannot read or write health records", async () => {
  const outsiderDb = dbFor("outsider");
  await assertFails(
    getDoc(doc(outsiderDb, `${RECORDS_PATH}/${HEALTH_RECORD_ID}`)),
  );
  await assertFails(
    setDoc(
      doc(outsiderDb, `${RECORDS_PATH}/outsider-write`),
      createPayload("admin"),
    ),
  );
  await assertFails(
    updateDoc(doc(outsiderDb, `${RECORDS_PATH}/${HEALTH_RECORD_ID}`), {
      title: "Intruder",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    deleteDoc(doc(outsiderDb, `${RECORDS_PATH}/${HEALTH_RECORD_ID}`)),
  );

  const outsiderFileId = "file-space-b";
  await assertSucceeds(
    setDoc(doc(outsiderDb, "spaces/space-b/healthRecords/record-b"), {
      recipientId: "rec-b",
      title: "Fictional space B document",
      category: "prescription",
      files: [
        {
          fileId: outsiderFileId,
          storagePath: `spaces/space-b/files/${outsiderFileId}`,
          originalName: "fictional-b.pdf",
          contentType: "application/pdf",
          sizeBytes: 512,
          uploadedByUid: "u-outsider",
          uploadedAt: timestampNow(),
        },
      ],
      createdByUid: "u-outsider",
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );

  const adminDb = dbFor("admin");
  await assertFails(
    getDoc(doc(adminDb, "spaces/space-b/healthRecords/record-b")),
  );
  await assertFails(
    setDoc(doc(adminDb, "spaces/space-b/healthRecords/intruder"), {
      recipientId: "rec-b",
      title: "Intruder document",
      category: "other",
      files: [
        {
          fileId: "file-intruder",
          storagePath: "spaces/space-b/files/file-intruder",
          originalName: "intruder.pdf",
          contentType: "application/pdf",
          sizeBytes: 512,
          uploadedByUid: "u-admin",
          uploadedAt: timestampNow(),
        },
      ],
      createdByUid: "u-admin",
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(doc(adminDb, "spaces/space-b/healthRecords/record-b"), {
      title: "Intruder",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    deleteDoc(doc(adminDb, "spaces/space-b/healthRecords/record-b")),
  );
});

test("health record create stays within the documented access-call budget and accepts minimal optional fields", async () => {
  const db = dbFor("admin");
  const minimal = withoutKey(
    withoutKey(withoutKey(createPayload("admin"), "appointmentId"), "recordDate"),
    "notes",
  );
  await assertSucceeds(
    setDoc(doc(db, `${RECORDS_PATH}/budget-minimal`), minimal),
  );

  const withAppointment = createPayload("caregiver");
  await assertSucceeds(
    setDoc(doc(dbFor("caregiver"), `${RECORDS_PATH}/budget-appointment`), withAppointment),
  );
});

test("health record create validates caller, ownership, links, and field values", async () => {
  const adminDb = dbFor("admin");
  const base = createPayload("admin");

  const invalidCases = [
    ["empty title", createPayload("admin", { title: "   " })],
    ["title too long", createPayload("admin", { title: "a".repeat(256) })],
    ["title not string", createPayload("admin", { title: 42 })],
    ["missing title", withoutKey(base, "title")],
    ["invalid category", createPayload("admin", { category: "lab_result" })],
    ["missing category", withoutKey(base, "category")],
    ["empty notes", createPayload("admin", { notes: "   " })],
    ["notes too long", createPayload("admin", { notes: "a".repeat(1001) })],
    ["notes not string", createPayload("admin", { notes: true })],
    ["notes null", createPayload("admin", { notes: null })],
    ["recordDate not timestamp", createPayload("admin", { recordDate: "2026-01-01" })],
    ["missing recipientId", withoutKey(base, "recipientId")],
    ["recipient bad id", createPayload("admin", { recipientId: "not an id!" })],
    ["recipient missing", createPayload("admin", { recipientId: "rec-missing" })],
    ["appointment missing", createPayload("admin", { appointmentId: "appt-missing" })],
    ["appointment bad id", createPayload("admin", { appointmentId: "not an id!" })],
    ["appointment from another space", createPayload("admin", { appointmentId: "appt-b" })],
    ["extra field", createPayload("admin", { extra: true })],
    ["createdBy mismatch", createPayload("admin", { createdByUid: "u-caregiver" })],
    ["client createdAt", createPayload("admin", { createdAt: FIXED_TIME })],
    ["client updatedAt", createPayload("admin", { updatedAt: FIXED_TIME })],
    ["files missing", withoutKey(base, "files")],
    ["files not list", createPayload("admin", { files: base.files[0] })],
    ["files empty", createPayload("admin", { files: [] })],
    [
      "too many files",
      createPayload("admin", {
        files: Array.from({ length: 6 }, (_, index) => ({
          ...base.files[0],
          fileId: `file-many-${index}`,
          storagePath: `spaces/space-a/files/file-many-${index}`,
        })),
      }),
    ],
    ["file extra field", createPayload("admin", {}, { extra: true })],
    ["file missing originalName", withoutFileKey(base, "originalName")],
    ["file missing uploadedAt", withoutFileKey(base, "uploadedAt")],
    ["file missing contentType", withoutFileKey(base, "contentType")],
    ["fileId bad", createPayload("admin", {}, { fileId: "bad.id" })],
    ["fileId path mismatch", createPayload("admin", {}, { fileId: "other-id" })],
    [
      "storagePath outside space",
      createPayload("admin", {}, {
        storagePath: "spaces/space-b/files/file-admin",
      }),
    ],
    [
      "storagePath other collection",
      createPayload("admin", {}, {
        storagePath: "spaces/space-a/photos/file-admin",
      }),
    ],
    [
      "storagePath nested path",
      createPayload("admin", {}, {
        storagePath: "spaces/space-a/files/nested/file-admin",
      }),
    ],
    ["originalName empty", createPayload("admin", {}, { originalName: "  " })],
    ["originalName too long", createPayload("admin", {}, { originalName: "a".repeat(256) })],
    ["contentType text/plain", createPayload("admin", {}, { contentType: "text/plain" })],
    ["contentType image/gif", createPayload("admin", {}, { contentType: "image/gif" })],
    ["sizeBytes empty", createPayload("admin", {}, { sizeBytes: 0 })],
    ["sizeBytes negative", createPayload("admin", {}, { sizeBytes: -1 })],
    ["sizeBytes too large", createPayload("admin", {}, { sizeBytes: MAX_DOCUMENT_BYTES + 1 })],
    ["sizeBytes not int", createPayload("admin", {}, { sizeBytes: 12.5 })],
    ["uploadedByUid mismatch", createPayload("admin", {}, { uploadedByUid: "u-caregiver" })],
    ["uploadedByUid bad id", createPayload("admin", {}, { uploadedByUid: "bad uid!" })],
    ["uploadedAt not timestamp", createPayload("admin", {}, { uploadedAt: FIXED_TIME.toDate().toISOString() })],
    ["uploadedAt too old", createPayload("admin", {}, { uploadedAt: timestampNow(-11 * 60 * 1000) })],
    ["uploadedAt too far future", createPayload("admin", {}, { uploadedAt: timestampNow(11 * 60 * 1000) })],
  ];

  for (const [index, [label, payload]] of invalidCases.entries()) {
    await assertWriteFails(
      setDoc(doc(adminDb, `${RECORDS_PATH}/invalid-${index}`), payload),
      label,
    );
  }
});

test("health record updates only allow title, category, notes, recordDate, and server updatedAt", async () => {
  const recordPath = `${RECORDS_PATH}/${HEALTH_RECORD_ID}`;

  for (const role of ["admin", "caregiver"]) {
    await resetFirestore();
    const db = dbFor(role);
    await assertSucceeds(
      updateDoc(doc(db, recordPath), {
        title: `Updated ${role} title`,
        category: "doctor_note",
        notes: "Updated fictional note.",
        recordDate: Timestamp.fromDate(new Date("2026-01-05T10:00:00Z")),
        updatedAt: serverTimestamp(),
      }),
    );
    const updated = await assertSucceeds(getDoc(doc(db, recordPath)));
    assert.equal(updated.get("title"), `Updated ${role} title`);
    assert.equal(updated.get("category"), "doctor_note");
    assert.equal(updated.get("notes"), "Updated fictional note.");

    await assertSucceeds(
      updateDoc(doc(db, recordPath), {
        notes: deleteField(),
        recordDate: deleteField(),
        updatedAt: serverTimestamp(),
      }),
    );
  }

  await resetFirestore();
  const adminDb = dbFor("admin");
  const base = await assertSucceeds(getDoc(doc(adminDb, recordPath)));
  const files = base.get("files");

  for (const [label, data] of [
    ["change files", { files: [{ ...files[0], originalName: "other.pdf" }], updatedAt: serverTimestamp() }],
    ["add files", { files: [...files, files[0]], updatedAt: serverTimestamp() }],
    ["delete files", { files: deleteField(), updatedAt: serverTimestamp() }],
    ["change recipientId", { recipientId: "rec-b", updatedAt: serverTimestamp() }],
    ["change appointmentId", { appointmentId: "appt-b", updatedAt: serverTimestamp() }],
    ["change createdByUid", { createdByUid: "u-caregiver", updatedAt: serverTimestamp() }],
    [
      "change createdAt",
      {
        createdAt: Timestamp.fromDate(new Date("2026-01-02T10:00:00Z")),
        updatedAt: serverTimestamp(),
      },
    ],
    ["extra field", { extra: true, updatedAt: serverTimestamp() }],
    ["empty title", { title: " ", updatedAt: serverTimestamp() }],
    ["title too long", { title: "a".repeat(256), updatedAt: serverTimestamp() }],
    ["invalid category", { category: "lab_result", updatedAt: serverTimestamp() }],
    ["empty notes", { notes: " ", updatedAt: serverTimestamp() }],
    ["notes too long", { notes: "a".repeat(1001), updatedAt: serverTimestamp() }],
    ["recordDate not timestamp", { recordDate: "2026-01-05", updatedAt: serverTimestamp() }],
    ["client updatedAt", { title: "x", updatedAt: FIXED_TIME }],
    ["missing updatedAt", { title: "x" }],
  ]) {
    await assertWriteFails(updateDoc(doc(adminDb, recordPath), data), label);
  }
});

test("health record deletes are allowed only for active admins and caregivers", async () => {
  for (const role of ["admin", "caregiver"]) {
    await resetFirestore();
    await assertSucceeds(
      deleteDoc(doc(dbFor(role), `${RECORDS_PATH}/${HEALTH_RECORD_ID}`)),
    );
  }

  for (const role of [
    "care_recipient",
    "suspended",
    "removed",
    "outsider",
    "signed_out",
  ]) {
    await resetFirestore();
    await assertWriteFails(
      deleteDoc(doc(dbFor(role), `${RECORDS_PATH}/${HEALTH_RECORD_ID}`)),
      `${role} delete`,
    );
    await assertSucceeds(
      getDoc(doc(dbFor("admin"), `${RECORDS_PATH}/${HEALTH_RECORD_ID}`)),
    );
  }
});
