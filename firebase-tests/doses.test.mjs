import test, { after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import {
  collection,
  getDocs,
  query,
  where,
  serverTimestamp,
} from "firebase/firestore";
import {
  testEnv,
  resetFirestore,
  dbFor,
  assertFails,
  assertSucceeds,
  doc,
  getDoc,
  setDoc,
  updateDoc,
  deleteDoc,
  DOSE_ID,
  makeDose,
  FIXED_TIME,
} from "./helpers.mjs";

const DOSES_PATH = "spaces/space-a/doses";

beforeEach(async () => {
  await resetFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

test("active members can read and list doses; others cannot", async () => {
  for (const role of ["admin", "caregiver", "care_recipient"]) {
    const db = dbFor(role);
    const snapshot = await assertSucceeds(
      getDoc(doc(db, `${DOSES_PATH}/${DOSE_ID}`)),
    );
    assert.equal(snapshot.get("status"), "pending");
    const list = await assertSucceeds(getDocs(collection(db, DOSES_PATH)));
    assert.equal(list.size, 1);
    const today = await assertSucceeds(
      getDocs(query(collection(db, DOSES_PATH), where("localDate", "==", "2026-01-01"))),
    );
    assert.equal(today.size, 1);
  }

  for (const role of ["suspended", "removed", "outsider", "signed_out"]) {
    const db = dbFor(role);
    await assertFails(getDoc(doc(db, `${DOSES_PATH}/${DOSE_ID}`)));
    await assertFails(getDocs(collection(db, DOSES_PATH)));
  }

  await assertFails(getDoc(doc(dbFor("admin"), `spaces/space-b/doses/${DOSE_ID}`)));
  await assertFails(getDocs(collection(dbFor("admin"), "spaces/space-b/doses")));
});

test("no client role can create, update, or delete a dose, including admin", async () => {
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

    await assertFails(
      setDoc(
        doc(db, `${DOSES_PATH}/dose-new-${role}`),
        makeDose({
          scheduledAt: serverTimestamp(),
          status: "taken",
          confirmedByUid: "u-admin",
          confirmedAt: FIXED_TIME,
        }),
      ),
    );

    await assertFails(
      updateDoc(doc(db, `${DOSES_PATH}/${DOSE_ID}`), {
        status: "taken",
        confirmedByUid: "u-admin",
        confirmedAt: serverTimestamp(),
      }),
    );

    await assertFails(
      setDoc(doc(db, `${DOSES_PATH}/${DOSE_ID}`), makeDose({ status: "taken" })),
    );

    await assertFails(deleteDoc(doc(db, `${DOSES_PATH}/${DOSE_ID}`)));
  }

  const dose = await getDoc(doc(dbFor("admin"), `${DOSES_PATH}/${DOSE_ID}`));
  assert.equal(dose.get("status"), "pending");
  assert.equal(dose.get("confirmedByUid"), undefined);
  assert.equal(dose.get("confirmedAt"), undefined);
});
