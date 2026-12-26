import test, { after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { Timestamp, serverTimestamp, deleteField } from "firebase/firestore";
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
} from "./helpers.mjs";

beforeEach(async () => {
  await resetFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

const OLD_TIME = FIXED_TIME;
// Must differ from the fixture values, otherwise the write would be a no-op
// on the protected field and diff().affectedKeys() would not list it.
const DIFFERENT_TIME = Timestamp.fromDate(new Date("2025-06-01T10:00:00Z"));

test("owner reads own user doc and mirror; other users cannot", async () => {
  const adminDb = dbFor("admin");
  const caregiverDb = dbFor("caregiver");

  await assertSucceeds(getDoc(doc(adminDb, "users/u-admin")));
  await assertSucceeds(getDoc(doc(adminDb, "users/u-admin/spaces/space-a")));
  await assertFails(getDoc(doc(adminDb, "users/u-caregiver")));
  await assertFails(getDoc(doc(adminDb, "users/u-caregiver/spaces/space-a")));
  await assertFails(getDoc(doc(caregiverDb, "users/u-admin")));
  await assertFails(getDoc(doc(caregiverDb, "users/u-admin/spaces/space-a")));
});

test("signed-out cannot read or write user docs or mirrors", async () => {
  const anonDb = dbFor("signed_out");
  await assertFails(getDoc(doc(anonDb, "users/u-admin")));
  await assertFails(getDoc(doc(anonDb, "users/u-admin/spaces/space-a")));
  await assertFails(
    updateDoc(doc(anonDb, "users/u-admin"), {
      fullName: "Hacked",
      updatedAt: serverTimestamp(),
    }),
  );
});

test("owner can update fullName with server time", async () => {
  const adminDb = dbFor("admin");
  await assertSucceeds(
    updateDoc(doc(adminDb, "users/u-admin"), {
      fullName: "Updated Fictional Name",
      updatedAt: serverTimestamp(),
    }),
  );
  const snap = await getDoc(doc(adminDb, "users/u-admin"));
  assert.equal(snap.get("fullName"), "Updated Fictional Name");
  assert.equal(snap.get("email"), "u-admin@example.test");
});

test("owner cannot update email, createdAt, add extra fields, or change other docs", async () => {
  const adminDb = dbFor("admin");
  const path = "users/u-admin";

  await assertFails(updateDoc(doc(adminDb, path), { email: "hacked@example.test" }));
  await assertFails(
    updateDoc(doc(adminDb, path), {
      fullName: "Valid Name",
      updatedAt: serverTimestamp(),
      email: "hacked@example.test",
    }),
  );
  await assertFails(
    updateDoc(doc(adminDb, path), {
      fullName: "Valid Name",
      updatedAt: serverTimestamp(),
      isAdmin: true,
    }),
  );
  await assertFails(
    updateDoc(doc(adminDb, path), {
      createdAt: DIFFERENT_TIME,
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(doc(dbFor("caregiver"), "users/u-admin"), {
      fullName: "Other User Edit",
      updatedAt: serverTimestamp(),
    }),
  );
});

test("users name edit validates types, lengths, and updatedAt server time", async () => {
  const adminDb = dbFor("admin");
  const userRef = doc(adminDb, "users/u-admin");

  await assertFails(updateDoc(userRef, { fullName: 123, updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(userRef, { fullName: null, updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(userRef, { fullName: "", updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(userRef, { fullName: "   ", updatedAt: serverTimestamp() }));
  await assertFails(
    updateDoc(userRef, { fullName: "a".repeat(101), updatedAt: serverTimestamp() }),
  );
  await assertFails(updateDoc(userRef, { fullName: "Valid Name" }));
  await assertFails(updateDoc(userRef, { fullName: "Valid Name", updatedAt: OLD_TIME }));
  await assertFails(
    updateDoc(userRef, { fullName: "Valid Name", updatedAt: deleteField() }),
  );
});

test("clients never create or delete user docs or mirrors", async () => {
  const adminDb = dbFor("admin");
  await assertFails(
    setDoc(doc(adminDb, "users/u-new"), {
      fullName: "New User",
      email: "new@example.test",
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(deleteDoc(doc(adminDb, "users/u-admin")));
  await assertFails(
    setDoc(doc(adminDb, "users/u-admin/spaces/space-new"), {
      spaceId: "space-new",
      spaceName: "New",
      role: "admin",
      joinedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(doc(adminDb, "users/u-admin/spaces/space-a"), {
      spaceName: "Changed",
    }),
  );
  await assertFails(deleteDoc(doc(adminDb, "users/u-admin/spaces/space-a")));
});

test("users LIST: a signed-in user cannot list the whole users collection", async () => {
  await assertFails(getDocs(collection(dbFor("admin"), "users")));
  await assertFails(getDocs(collection(dbFor("caregiver"), "users")));
  await assertFails(getDocs(collection(dbFor("signed_out"), "users")));
});

test("mirror LIST: a user cannot list another user's space mirrors", async () => {
  await assertFails(getDocs(collection(dbFor("admin"), "users/u-caregiver/spaces")));
  await assertSucceeds(getDocs(collection(dbFor("admin"), "users/u-admin/spaces")));
});
