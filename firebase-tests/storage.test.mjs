import test, { after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { ref, uploadBytes, getBytes, getMetadata, deleteObject } from "firebase/storage";
import { testEnv, contextFor } from "./helpers.mjs";

beforeEach(async () => {
  await testEnv.clearStorage();
});

after(async () => {
  await testEnv.cleanup();
});

test("storage rules deny everything (temporary emulator-check rule is gone)", async () => {
  const bytes = new Uint8Array([1, 2, 3, 4]);

  // Seed an object bypassing rules so reads are denied by the rules and not by
  // the object being absent.
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const storage = context.storage();
    await uploadBytes(ref(storage, "spaces/space-a/files/existing.pdf"), bytes);
    await uploadBytes(ref(storage, "spaces/space-a/photos/photo.jpg"), bytes);
  });

  const adminStorage = contextFor("admin").storage();
  const signedOutStorage = contextFor("signed_out").storage();

  const targets = [
    [adminStorage, "spaces/space-a/files/existing.pdf"],
    [adminStorage, "spaces/space-a/files/new.pdf"],
    [adminStorage, "spaces/space-a/photos/photo.jpg"],
    [adminStorage, "emulator-check/u-admin/check"],
    [signedOutStorage, "spaces/space-a/files/existing.pdf"],
    [signedOutStorage, "emulator-check/u-admin/check"],
  ];

  for (const [storage, path] of targets) {
    const objectRef = ref(storage, path);
    await assert.rejects(getMetadata(objectRef));
    await assert.rejects(getBytes(objectRef));
    await assert.rejects(uploadBytes(objectRef, bytes));
    await assert.rejects(deleteObject(objectRef));
  }
});
