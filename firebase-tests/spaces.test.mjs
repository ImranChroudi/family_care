import test, { after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import {
  Timestamp,
  serverTimestamp,
  deleteField,
  query,
  limit,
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
} from "./helpers.mjs";

beforeEach(async () => {
  await resetFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

const OLD_TIME = FIXED_TIME;
// Must differ from the fixture value, otherwise the write would be a no-op on
// the protected field and diff().affectedKeys() would not list createdAt.
const DIFFERENT_TIME = Timestamp.fromDate(new Date("2025-06-01T10:00:00Z"));

test("space read: active members only; suspended, removed, outsider, signed-out denied", async () => {
  for (const role of ["admin", "caregiver", "care_recipient"]) {
    await assertSucceeds(getDoc(doc(dbFor(role), "spaces/space-a")));
  }
  for (const role of ["suspended", "removed", "outsider", "signed_out"]) {
    await assertFails(getDoc(doc(dbFor(role), "spaces/space-a")));
  }
});

test("spaces LIST: cannot list whole spaces collection; spaces are read by id", async () => {
  await assertFails(getDocs(collection(dbFor("admin"), "spaces")));
  await assertFails(getDocs(collection(dbFor("caregiver"), "spaces")));
  await assertFails(getDocs(collection(dbFor("care_recipient"), "spaces")));
  await assertFails(getDocs(collection(dbFor("outsider"), "spaces")));
  await assertFails(getDocs(collection(dbFor("signed_out"), "spaces")));
});

test("space name edit: admin only, valid name and server updatedAt", async () => {
  const adminDb = dbFor("admin");
  await assertSucceeds(
    updateDoc(doc(adminDb, "spaces/space-a"), {
      name: "Renamed Space",
      updatedAt: serverTimestamp(),
    }),
  );
  const snap = await getDoc(doc(adminDb, "spaces/space-a"));
  assert.equal(snap.get("name"), "Renamed Space");

  for (const role of ["caregiver", "care_recipient", "suspended", "removed", "outsider", "signed_out"]) {
    await assertFails(
      updateDoc(doc(dbFor(role), "spaces/space-a"), {
        name: "Hacked",
        updatedAt: serverTimestamp(),
      }),
    );
  }
});

test("space name edit validates types, lengths, extra fields, server time", async () => {
  const adminDb = dbFor("admin");
  const spaceRef = doc(adminDb, "spaces/space-a");

  await assertFails(updateDoc(spaceRef, { name: 42, updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(spaceRef, { name: null, updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(spaceRef, { name: "", updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(spaceRef, { name: "   ", updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(spaceRef, { name: "a".repeat(101), updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(spaceRef, { name: "Valid", updatedAt: OLD_TIME }));
  await assertFails(updateDoc(spaceRef, { name: "Valid" }));
  await assertFails(updateDoc(spaceRef, { name: "Valid", updatedAt: deleteField() }));
  await assertFails(
    updateDoc(spaceRef, {
      name: "Valid",
      updatedAt: serverTimestamp(),
      createdByUid: "u-caregiver",
    }),
  );
  await assertFails(
    updateDoc(spaceRef, {
      name: "Valid",
      updatedAt: serverTimestamp(),
      extraField: true,
    }),
  );
});

test("spaces cannot be created or deleted from clients", async () => {
  const adminDb = dbFor("admin");
  await assertFails(
    setDoc(doc(adminDb, "spaces/space-new"), {
      name: "New Space",
      createdByUid: "u-admin",
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(deleteDoc(doc(adminDb, "spaces/space-a")));
  await assertFails(deleteDoc(doc(dbFor("signed_out"), "spaces/space-a")));
});

test("members read and LIST: active members of the space only", async () => {
  for (const role of ["admin", "caregiver", "care_recipient"]) {
    await assertSucceeds(getDoc(doc(dbFor(role), "spaces/space-a/members/u-admin")));
    const members = await assertSucceeds(
      getDocs(collection(dbFor(role), "spaces/space-a/members")),
    );
    assert.equal(members.size, 5);
  }

  await assertSucceeds(getDoc(doc(dbFor("outsider"), "spaces/space-b/members/u-outsider")));
  await assertSucceeds(getDocs(collection(dbFor("outsider"), "spaces/space-b/members")));

  for (const role of ["suspended", "removed", "outsider", "signed_out"]) {
    await assertFails(getDoc(doc(dbFor(role), "spaces/space-a/members/u-admin")));
    await assertFails(getDocs(collection(dbFor(role), "spaces/space-a/members")));
  }
  await assertFails(getDocs(collection(dbFor("admin"), "spaces/space-b/members")));
  await assertFails(getDocs(collection(dbFor("caregiver"), "spaces/space-b/members")));
});

test("members are never writable by clients, not even by an admin", async () => {
  const adminDb = dbFor("admin");
  await assertFails(
    setDoc(doc(adminDb, "spaces/space-a/members/u-new"), {
      role: "caregiver",
      status: "active",
      displayName: "New Member",
      joinedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(doc(adminDb, "spaces/space-a/members/u-admin"), { role: "caregiver" }),
  );
  await assertFails(
    updateDoc(doc(adminDb, "spaces/space-a/members/u-caregiver"), { status: "suspended" }),
  );
  await assertFails(deleteDoc(doc(adminDb, "spaces/space-a/members/u-caregiver")));
  await assertFails(
    updateDoc(doc(dbFor("caregiver"), "spaces/space-a/members/u-caregiver"), {
      role: "admin",
    }),
  );
});

test("recipients read: active members including care_recipient; others denied", async () => {
  for (const role of ["admin", "caregiver", "care_recipient"]) {
    await assertSucceeds(getDoc(doc(dbFor(role), "spaces/space-a/recipients/rec-a")));
  }
  for (const role of ["suspended", "removed", "outsider", "signed_out"]) {
    await assertFails(getDoc(doc(dbFor(role), "spaces/space-a/recipients/rec-a")));
  }
});

test("recipients query with limit(1): active members only; outsiders denied", async () => {
  for (const role of ["admin", "caregiver", "care_recipient"]) {
    const snapshot = await assertSucceeds(
      getDocs(
        query(collection(dbFor(role), "spaces/space-a/recipients"), limit(1)),
      ),
    );
    assert.equal(snapshot.size, 1);
  }
  for (const role of ["suspended", "removed", "outsider", "signed_out"]) {
    await assertFails(
      getDocs(
        query(collection(dbFor(role), "spaces/space-a/recipients"), limit(1)),
      ),
    );
  }
  await assertFails(
    getDocs(
      query(collection(dbFor("admin"), "spaces/space-b/recipients"), limit(1)),
    ),
  );
});

test("recipient edit: admin may update fullName, dateOfBirth, timeZone, updatedAt", async () => {
  const adminDb = dbFor("admin");
  const recipientRef = doc(adminDb, "spaces/space-a/recipients/rec-a");

  await assertSucceeds(
    updateDoc(recipientRef, {
      fullName: "Recipient A Updated",
      timeZone: "UTC",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertSucceeds(
    updateDoc(recipientRef, {
      dateOfBirth: FIXED_TIME,
      updatedAt: serverTimestamp(),
    }),
  );
  await assertSucceeds(
    updateDoc(recipientRef, {
      dateOfBirth: deleteField(),
      updatedAt: serverTimestamp(),
    }),
  );
});

test("recipient edit: admin cannot change linkedUid, relationships, or createdAt", async () => {
  const adminDb = dbFor("admin");
  const recipientRef = doc(adminDb, "spaces/space-a/recipients/rec-a");

  await assertFails(
    updateDoc(recipientRef, {
      linkedUid: "u-attacker",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(recipientRef, {
      relationships: { "u-admin": "Hacked" },
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(recipientRef, {
      createdAt: DIFFERENT_TIME,
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(recipientRef, {
      linkedUid: deleteField(),
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(recipientRef, {
      relationships: deleteField(),
      updatedAt: serverTimestamp(),
    }),
  );
});

test("recipient edit: caregiver, care_recipient, suspended, removed, outsider denied", async () => {
  for (const role of ["caregiver", "care_recipient", "suspended", "removed", "outsider"]) {
    await assertFails(
      updateDoc(doc(dbFor(role), "spaces/space-a/recipients/rec-a"), {
        fullName: "Unauthorized Edit",
        updatedAt: serverTimestamp(),
      }),
    );
  }
});

test("recipient edit validates types, lengths, timeZone, extra fields, server time", async () => {
  const adminDb = dbFor("admin");
  const recipientRef = doc(adminDb, "spaces/space-a/recipients/rec-a");

  await assertFails(updateDoc(recipientRef, { fullName: 5, updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(recipientRef, { fullName: null, updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(recipientRef, { fullName: "", updatedAt: serverTimestamp() }));
  await assertFails(
    updateDoc(recipientRef, { fullName: "a".repeat(101), updatedAt: serverTimestamp() }),
  );
  await assertFails(updateDoc(recipientRef, { timeZone: 99, updatedAt: serverTimestamp() }));
  await assertFails(
    updateDoc(recipientRef, { timeZone: "Not A Time Zone!", updatedAt: serverTimestamp() }),
  );
  await assertFails(
    updateDoc(recipientRef, { timeZone: "a".repeat(65), updatedAt: serverTimestamp() }),
  );
  await assertFails(
    updateDoc(recipientRef, { dateOfBirth: "2020-01-01", updatedAt: serverTimestamp() }),
  );
  await assertFails(
    updateDoc(recipientRef, {
      fullName: "Valid",
      updatedAt: serverTimestamp(),
      extraField: "nope",
    }),
  );
  await assertFails(updateDoc(recipientRef, { fullName: "Valid", updatedAt: OLD_TIME }));
  await assertFails(updateDoc(recipientRef, { fullName: "Valid" }));
});

test("recipients cannot be created or deleted from clients; two-space isolation", async () => {
  const adminDb = dbFor("admin");
  await assertFails(
    setDoc(doc(adminDb, "spaces/space-a/recipients/rec-new"), {
      fullName: "New Recipient",
      timeZone: "Africa/Casablanca",
      relationships: {},
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(deleteDoc(doc(adminDb, "spaces/space-a/recipients/rec-a")));
  await assertFails(
    updateDoc(doc(dbFor("outsider"), "spaces/space-a/recipients/rec-a"), {
      fullName: "Cross Space Edit",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(getDoc(doc(dbFor("admin"), "spaces/space-b/recipients/rec-b")));
});

test("audit: admin reads only; no client writes at all", async () => {
  await assertSucceeds(getDoc(doc(dbFor("admin"), "spaces/space-a/audit/audit-1")));
  await assertSucceeds(getDocs(collection(dbFor("admin"), "spaces/space-a/audit")));

  for (const role of ["caregiver", "care_recipient", "suspended", "removed", "outsider", "signed_out"]) {
    await assertFails(getDoc(doc(dbFor(role), "spaces/space-a/audit/audit-1")));
    await assertFails(getDocs(collection(dbFor(role), "spaces/space-a/audit")));
  }

  const adminDb = dbFor("admin");
  await assertFails(
    setDoc(doc(adminDb, "spaces/space-a/audit/audit-new"), {
      action: "fake.event",
      actorUid: "u-admin",
      entityType: "space",
      entityId: "space-a",
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    updateDoc(doc(adminDb, "spaces/space-a/audit/audit-1"), { action: "changed" }),
  );
  await assertFails(deleteDoc(doc(adminDb, "spaces/space-a/audit/audit-1")));
  await assertFails(getDocs(collection(adminDb, "spaces/space-b/audit")));
  await assertFails(getDoc(doc(adminDb, "spaces/space-b/audit/audit-1")));
});

// Heaviest rule path: isAdmin() costs 3 document access calls in the worst
// case (exists + get status + get role on the caller's own member doc).
// These admin-only updates must succeed, proving the rules stay under the
// platform limit of 10 access calls per single-document request.
test("heaviest path: admin recipient edit and invitation revoke succeed", async () => {
  const adminDb = dbFor("admin");
  await assertSucceeds(
    updateDoc(doc(adminDb, "spaces/space-a/recipients/rec-a"), {
      fullName: "Recipient A Heaviest",
      updatedAt: serverTimestamp(),
    }),
  );
  await assertSucceeds(
    updateDoc(doc(adminDb, "spaces/space-a/invitations/inv-pending"), {
      status: "revoked",
    }),
  );
});
