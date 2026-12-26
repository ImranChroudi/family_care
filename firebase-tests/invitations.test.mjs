import test, { after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { query, serverTimestamp, where } from "firebase/firestore";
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

test("invitations read and LIST: admin only", async () => {
  const adminDb = dbFor("admin");
  await assertSucceeds(getDoc(doc(adminDb, "spaces/space-a/invitations/inv-pending")));
  const snap = await assertSucceeds(
    getDocs(collection(adminDb, "spaces/space-a/invitations")),
  );
  assert.equal(snap.size, 4);

  for (const role of ["caregiver", "care_recipient", "suspended", "removed", "outsider", "signed_out"]) {
    await assertFails(getDoc(doc(dbFor(role), "spaces/space-a/invitations/inv-pending")));
    await assertFails(getDocs(collection(dbFor(role), "spaces/space-a/invitations")));
  }
  await assertFails(getDocs(collection(adminDb, "spaces/space-b/invitations")));
});

test("pending invitations query: admin only", async () => {
  const adminDb = dbFor("admin");
  const pendingQuery = collection(adminDb, "spaces/space-a/invitations");
  const snap = await assertSucceeds(
    getDocs(query(pendingQuery, where("status", "==", "pending"))),
  );
  assert.equal(snap.size, 1);
  assert.equal(snap.docs[0].get("status"), "pending");

  for (const role of ["caregiver", "care_recipient", "suspended", "removed", "outsider", "signed_out"]) {
    await assertFails(
      getDocs(
        query(
          collection(dbFor(role), "spaces/space-a/invitations"),
          where("status", "==", "pending"),
        ),
      ),
    );
  }
});

test("admin may revoke a pending invitation by changing status only", async () => {
  const adminDb = dbFor("admin");
  await assertSucceeds(
    updateDoc(doc(adminDb, "spaces/space-a/invitations/inv-pending"), {
      status: "revoked",
    }),
  );
  const snap = await getDoc(doc(adminDb, "spaces/space-a/invitations/inv-pending"));
  assert.equal(snap.get("status"), "revoked");
});

test("admin cannot accept, expire, or edit other invitation fields", async () => {
  const adminDb = dbFor("admin");
  const pendingRef = doc(adminDb, "spaces/space-a/invitations/inv-pending");

  await assertFails(updateDoc(pendingRef, { status: "accepted" }));
  await assertFails(updateDoc(pendingRef, { status: "expired" }));
  await assertFails(updateDoc(pendingRef, { email: "other@example.test" }));
  await assertFails(updateDoc(pendingRef, { role: "admin" }));
  await assertFails(updateDoc(pendingRef, { expiresAt: FIXED_TIME }));
  await assertFails(updateDoc(pendingRef, { acceptedAt: FIXED_TIME }));
  await assertFails(
    updateDoc(pendingRef, { status: "revoked", role: "admin" }),
  );
  await assertFails(
    updateDoc(pendingRef, { status: "revoked", email: "other@example.test" }),
  );
});

test("only a pending invitation can be revoked; non-admin roles cannot revoke", async () => {
  const adminDb = dbFor("admin");
  for (const id of ["inv-accepted", "inv-expired", "inv-revoked"]) {
    await assertFails(
      updateDoc(doc(adminDb, `spaces/space-a/invitations/${id}`), { status: "revoked" }),
    );
  }
  for (const role of ["caregiver", "care_recipient", "suspended", "removed", "outsider"]) {
    await assertFails(
      updateDoc(doc(dbFor(role), "spaces/space-a/invitations/inv-pending"), {
        status: "revoked",
      }),
    );
  }
});

test("invitations cannot be created or deleted from clients", async () => {
  const adminDb = dbFor("admin");
  await assertFails(
    setDoc(doc(adminDb, "spaces/space-a/invitations/inv-new"), {
      email: "new@example.test",
      role: "caregiver",
      status: "pending",
      invitedByUid: "u-admin",
      expiresAt: FIXED_TIME,
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(deleteDoc(doc(adminDb, "spaces/space-a/invitations/inv-pending")));
  await assertFails(
    setDoc(doc(dbFor("caregiver"), "spaces/space-a/invitations/inv-new"), {
      email: "new@example.test",
      role: "admin",
      status: "pending",
      invitedByUid: "u-caregiver",
      expiresAt: FIXED_TIME,
      createdAt: serverTimestamp(),
    }),
  );
});

test("invitationSecrets: no client access at all, including admin", async () => {
  for (const role of ["admin", "caregiver", "care_recipient", "suspended", "removed", "outsider", "signed_out"]) {
    const db = dbFor(role);
    const secretRef = doc(db, "invitationSecrets/inv-pending");
    await assertFails(getDoc(secretRef));
    await assertFails(getDocs(collection(db, "invitationSecrets")));
    await assertFails(updateDoc(secretRef, { tokenHash: "hacked" }));
    await assertFails(deleteDoc(secretRef));
    await assertFails(
      setDoc(doc(db, `invitationSecrets/new-${role}`), {
        spaceId: "space-a",
        email: "new@example.test",
        tokenHash: "hash",
      }),
    );
  }
});
