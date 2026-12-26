import test, { after, beforeEach } from "node:test";
import {
  testEnv,
  resetFirestore,
  dbFor,
  assertFails,
  doc,
  getDoc,
  collection,
  setDoc,
  updateDoc,
  deleteDoc,
} from "./helpers.mjs";

beforeEach(async () => {
  await resetFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

test("signed-out users can do nothing on Task 3b paths", async () => {
  const db = dbFor("signed_out");
  const paths = [
    "users/u-admin",
    "users/u-admin/spaces/space-a",
    "spaces/space-a",
    "spaces/space-a/members/u-admin",
    "spaces/space-a/recipients/rec-a",
    "spaces/space-a/invitations/inv-pending",
    "spaces/space-a/audit/audit-1",
    "invitationSecrets/inv-pending",
  ];
  for (const path of paths) {
    await assertFails(getDoc(doc(db, path)));
    await assertFails(updateDoc(doc(db, path), { hacked: true }));
    await assertFails(deleteDoc(doc(db, path)));
  }
  await assertFails(
    setDoc(doc(db, "users/u-anon"), {
      fullName: "Anon",
      email: "anon@example.test",
      createdAt: new Date(),
      updatedAt: new Date(),
    }),
  );
});

test("undeclared paths stay default-denied, even for an admin", async () => {
  const adminDb = dbFor("admin");
  const undeclared = [
    "spaces/space-a/medications/med-1",
    "spaces/space-a/doses/dose-1",
    "spaces/space-a/tasks/task-1",
    "spaces/space-a/appointments/appt-1",
    "spaces/space-a/healthRecords/rec-1",
    "spaces/space-a/unknown/thing-1",
    "users/u-admin/notifications/notif-1",
    "users/u-admin/settings/notifications",
    "users/u-admin/devices/dev-1",
    "audit/root-event",
    "someOtherCollection/doc-1",
  ];
  for (const path of undeclared) {
    await assertFails(getDoc(doc(adminDb, path)));
    await assertFails(setDoc(doc(adminDb, path), { test: true }));
    await assertFails(updateDoc(doc(adminDb, path), { test: true }));
    await assertFails(deleteDoc(doc(adminDb, path)));
  }
});

test("the old temporary emulatorCheck rule is gone", async () => {
  const adminDb = dbFor("admin");
  await assertFails(getDoc(doc(adminDb, "emulatorCheck/u-admin")));
  await assertFails(
    setDoc(doc(adminDb, "emulatorCheck/u-admin"), { ok: true }),
  );
  await assertFails(
    setDoc(doc(adminDb, "spaces/space-a/emulatorCheck/u-admin"), { ok: true }),
  );
});
