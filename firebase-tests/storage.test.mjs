import test, { after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import {
  ref,
  uploadBytes,
  getBytes,
  getMetadata,
  deleteObject,
  updateMetadata,
} from "firebase/storage";
import {
  testEnv,
  contextFor,
  assertSucceeds,
  SPACE_A,
  SPACE_B,
} from "./helpers.mjs";

const MAX_DOCUMENT_BYTES = 10 * 1024 * 1024;
const DOCUMENT_CONTENT_TYPES = ["application/pdf", "image/jpeg", "image/png"];

beforeEach(async () => {
  await testEnv.clearStorage();
});

after(async () => {
  await testEnv.cleanup();
});

function documentPath(spaceId, fileId) {
  return `spaces/${spaceId}/files/${fileId}`;
}

function bytesOfSize(size) {
  return new Uint8Array(size);
}

function storageFor(role) {
  return contextFor(role).storage();
}

async function seedFile(path, contentType = "application/pdf", size = 1024) {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await uploadBytes(ref(context.storage(), path), bytesOfSize(size), {
      contentType,
    });
  });
}

async function assertStorageDenied(action, label) {
  await assert.rejects(action, undefined, label);
}

test("storage rules: admin and caregiver can read, create, and delete documents in their space", async () => {
  for (const role of ["admin", "caregiver"]) {
    for (const contentType of DOCUMENT_CONTENT_TYPES) {
      const fileId = `${role}-${contentType.replace(/[^a-z]/g, "-")}`;
      const objectRef = ref(storageFor(role), documentPath(SPACE_A, fileId));
      const bytes = bytesOfSize(128);

      await uploadBytes(objectRef, bytes, { contentType });
      const metadata = await getMetadata(objectRef);
      assert.equal(metadata.contentType, contentType);
      const downloaded = await getBytes(objectRef);
      assert.equal(downloaded.byteLength, bytes.byteLength);
      await deleteObject(objectRef);
      await assert.rejects(getMetadata(objectRef));
    }
  }

  const seededPath = documentPath(SPACE_A, "seeded-read");
  await seedFile(seededPath);
  for (const role of ["admin", "caregiver"]) {
    const objectRef = ref(storageFor(role), seededPath);
    const metadata = await getMetadata(objectRef);
    assert.equal(metadata.size, 1024);
    const bytes = await getBytes(objectRef);
    assert.equal(bytes.byteLength, 1024);
  }

  await deleteObject(ref(storageFor("admin"), seededPath));
  await assert.rejects(getMetadata(ref(storageFor("admin"), seededPath)));
});

test("storage rules: care_recipient, suspended, removed, outsider, and signed-out users are denied", async () => {
  const path = documentPath(SPACE_A, "seeded-denied");
  await seedFile(path);

  for (const role of [
    "care_recipient",
    "suspended",
    "removed",
    "outsider",
    "signed_out",
  ]) {
    const objectRef = ref(storageFor(role), path);
    await assertStorageDenied(getMetadata(objectRef), `${role} read metadata`);
    await assertStorageDenied(getBytes(objectRef), `${role} read bytes`);
    await assertStorageDenied(deleteObject(objectRef), `${role} delete`);
    await assertStorageDenied(
      uploadBytes(
        ref(storageFor(role), documentPath(SPACE_A, `${role}-upload`)),
        bytesOfSize(64),
        { contentType: "application/pdf" },
      ),
      `${role} create`,
    );
  }
});

test("storage rules: another space's files cannot be read or written", async () => {
  const spaceBPath = documentPath(SPACE_B, "seeded-b");
  await seedFile(spaceBPath);

  await assertStorageDenied(
    getMetadata(ref(storageFor("outsider"), documentPath(SPACE_A, "seeded-read"))),
    "outsider read space A",
  );
  await assertStorageDenied(
    uploadBytes(
      ref(storageFor("outsider"), documentPath(SPACE_A, "outsider-write")),
      bytesOfSize(64),
      { contentType: "application/pdf" },
    ),
    "outsider write space A",
  );
  await assertStorageDenied(
    deleteObject(ref(storageFor("outsider"), documentPath(SPACE_A, "seeded-read"))),
    "outsider delete space A",
  );

  await assertStorageDenied(
    getMetadata(ref(storageFor("admin"), spaceBPath)),
    "space A admin read space B",
  );
  await assertStorageDenied(
    uploadBytes(
      ref(storageFor("admin"), documentPath(SPACE_B, "admin-intruder")),
      bytesOfSize(64),
      { contentType: "application/pdf" },
    ),
    "space A admin write space B",
  );
  await assertStorageDenied(
    deleteObject(ref(storageFor("admin"), spaceBPath)),
    "space A admin delete space B",
  );

  const outsiderRef = ref(storageFor("outsider"), documentPath(SPACE_B, "own-file"));
  await uploadBytes(outsiderRef, bytesOfSize(64), {
    contentType: "image/png",
  });
  await deleteObject(outsiderRef);
});

test("storage rules: wrong content type, empty file, and oversized file are rejected", async () => {
  const objectRef = ref(storageFor("admin"), documentPath(SPACE_A, "type-check"));

  for (const contentType of [
    "text/plain",
    "image/gif",
    "application/octet-stream",
    "application/pdf; charset=utf-8",
  ]) {
    await assertStorageDenied(
      uploadBytes(objectRef, bytesOfSize(64), { contentType }),
      `content type ${contentType}`,
    );
  }

  await assertStorageDenied(
    uploadBytes(objectRef, bytesOfSize(0), { contentType: "application/pdf" }),
    "empty file",
  );

  await assertStorageDenied(
    uploadBytes(objectRef, bytesOfSize(MAX_DOCUMENT_BYTES + 1), {
      contentType: "application/pdf",
    }),
    "too large",
  );

  await assertSucceeds(
    uploadBytes(objectRef, bytesOfSize(MAX_DOCUMENT_BYTES), {
      contentType: "application/pdf",
    }),
  );
  await deleteObject(objectRef);
});

test("storage rules: overwrites and metadata updates are denied; create and delete only", async () => {
  const objectRef = ref(storageFor("admin"), documentPath(SPACE_A, "no-overwrite"));
  await uploadBytes(objectRef, bytesOfSize(64), { contentType: "application/pdf" });

  await assertStorageDenied(
    uploadBytes(objectRef, bytesOfSize(64), { contentType: "image/png" }),
    "overwrite",
  );
  await assertStorageDenied(
    updateMetadata(objectRef, { contentType: "image/png" }),
    "metadata update",
  );
  await assertSucceeds(deleteObject(objectRef));
});

test("storage rules: photos and other paths stay default-denied", async () => {
  for (const role of ["admin", "caregiver"]) {
    await assertStorageDenied(
      uploadBytes(
        ref(storageFor(role), `spaces/${SPACE_A}/photos/photo-1`),
        bytesOfSize(64),
        { contentType: "image/jpeg" },
      ),
      `${role} photo create`,
    );
    await assertStorageDenied(
      uploadBytes(
        ref(storageFor(role), "emulator-check/u-admin/check"),
        bytesOfSize(64),
        { contentType: "application/pdf" },
      ),
      `${role} undeclared path`,
    );
  }

  const photoPath = `spaces/${SPACE_A}/photos/photo-1`;
  await seedFile(photoPath, "image/jpeg");
  await assertStorageDenied(
    getMetadata(ref(storageFor("admin"), photoPath)),
    "photo read",
  );
  await assertStorageDenied(
    deleteObject(ref(storageFor("admin"), photoPath)),
    "photo delete",
  );
});

test("storage rules: invalid file ids are denied", async () => {
  for (const fileId of ["bad.pdf", "has space", "a/b"]) {
    await assertStorageDenied(
      uploadBytes(
        ref(storageFor("admin"), documentPath(SPACE_A, fileId)),
        bytesOfSize(64),
        { contentType: "application/pdf" },
      ),
      `file id ${fileId}`,
    );
  }
});
