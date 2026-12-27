import test, { after } from "node:test";
import assert from "node:assert/strict";
import { serverTimestamp, Timestamp } from "firebase/firestore";
import {
  testEnv,
  resetFirestore,
  contextFor,
  MEMBERS,
  ROLE_NAMES,
  doc,
  getDoc,
  setDoc,
  updateDoc,
  deleteDoc,
  FIXED_TIME,
  MEDICATION_ID,
  DOSE_ID,
  TASK_ID,
  APPOINTMENT_ID,
  HEALTH_RECORD_ID,
  makeMedication,
  makeDose,
  makeTask,
  makeAppointment,
  makeHealthRecord,
  makeHealthFile,
} from "./helpers.mjs";

after(async () => {
  await testEnv.cleanup();
});

// Access matrix from docs/DATABASE.md sections 5 and 6, for every path in
// Tasks 3b, 7, 11 and 12: path x role x operation. Written literally so any rule
// change that is not reflected here makes this test fail.
// Roles: admin, caregiver, care_recipient are active members of space-a;
// suspended and removed are non-active members of space-a; outsider is an
// active member of space-b; signed_out has no auth.
const YES = true;
const NO = false;

const EXPECTED = {
  users: {
    admin: { read: YES, create: NO, update: YES, delete: NO },
    caregiver: { read: YES, create: NO, update: YES, delete: NO },
    care_recipient: { read: YES, create: NO, update: YES, delete: NO },
    suspended: { read: YES, create: NO, update: YES, delete: NO },
    removed: { read: YES, create: NO, update: YES, delete: NO },
    outsider: { read: YES, create: NO, update: YES, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  mirror: {
    admin: { read: YES, create: NO, update: NO, delete: NO },
    caregiver: { read: YES, create: NO, update: NO, delete: NO },
    care_recipient: { read: YES, create: NO, update: NO, delete: NO },
    suspended: { read: YES, create: NO, update: NO, delete: NO },
    removed: { read: YES, create: NO, update: NO, delete: NO },
    outsider: { read: YES, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  space: {
    admin: { read: YES, create: NO, update: YES, delete: NO },
    caregiver: { read: YES, create: NO, update: NO, delete: NO },
    care_recipient: { read: YES, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  member: {
    admin: { read: YES, create: NO, update: NO, delete: NO },
    caregiver: { read: YES, create: NO, update: NO, delete: NO },
    care_recipient: { read: YES, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  recipient: {
    admin: { read: YES, create: NO, update: YES, delete: NO },
    caregiver: { read: YES, create: NO, update: NO, delete: NO },
    care_recipient: { read: YES, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  invitation: {
    admin: { read: YES, create: NO, update: YES, delete: NO },
    caregiver: { read: NO, create: NO, update: NO, delete: NO },
    care_recipient: { read: NO, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  medication: {
    admin: { read: YES, create: YES, update: YES, delete: NO },
    caregiver: { read: YES, create: YES, update: YES, delete: NO },
    care_recipient: { read: YES, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  dose: {
    admin: { read: YES, create: NO, update: NO, delete: NO },
    caregiver: { read: YES, create: NO, update: NO, delete: NO },
    care_recipient: { read: YES, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  task: {
    admin: { read: YES, create: YES, update: YES, delete: NO },
    caregiver: { read: YES, create: YES, update: YES, delete: NO },
    care_recipient: { read: NO, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  appointment: {
    admin: { read: YES, create: YES, update: YES, delete: NO },
    caregiver: { read: YES, create: YES, update: YES, delete: NO },
    care_recipient: { read: YES, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  healthRecord: {
    admin: { read: YES, create: YES, update: YES, delete: YES },
    caregiver: { read: YES, create: YES, update: YES, delete: YES },
    care_recipient: { read: NO, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  audit: {
    admin: { read: YES, create: NO, update: NO, delete: NO },
    caregiver: { read: NO, create: NO, update: NO, delete: NO },
    care_recipient: { read: NO, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
  invitationSecret: {
    admin: { read: NO, create: NO, update: NO, delete: NO },
    caregiver: { read: NO, create: NO, update: NO, delete: NO },
    care_recipient: { read: NO, create: NO, update: NO, delete: NO },
    suspended: { read: NO, create: NO, update: NO, delete: NO },
    removed: { read: NO, create: NO, update: NO, delete: NO },
    outsider: { read: NO, create: NO, update: NO, delete: NO },
    signed_out: { read: NO, create: NO, update: NO, delete: NO },
  },
};

function targetsFor(role) {
  const member = MEMBERS[role];
  const uid = member ? member.uid : null;
  const ownMirror = member
    ? `users/${uid}/spaces/${member.spaceId}`
    : "users/u-admin/spaces/space-a";
  const ownerBase = uid ? `users/${uid}` : "users/u-anon";
  return {
    users: {
      read: `users/${uid ?? "u-admin"}`,
      create: `users/new-${role}`,
      update: `users/${uid ?? "u-admin"}`,
      delete: `users/${uid ?? "u-admin"}`,
    },
    mirror: {
      read: ownMirror,
      create: `${ownerBase}/spaces/new-${role}`,
      update: ownMirror,
      delete: ownMirror,
    },
    space: {
      read: "spaces/space-a",
      create: `spaces/new-${role}`,
      update: "spaces/space-a",
      delete: "spaces/space-a",
    },
    member: {
      read: "spaces/space-a/members/u-caregiver",
      create: `spaces/space-a/members/new-${role}`,
      update: "spaces/space-a/members/u-caregiver",
      delete: "spaces/space-a/members/u-caregiver",
    },
    recipient: {
      read: "spaces/space-a/recipients/rec-a",
      create: `spaces/space-a/recipients/new-${role}`,
      update: "spaces/space-a/recipients/rec-a",
      delete: "spaces/space-a/recipients/rec-a",
    },
    invitation: {
      read: "spaces/space-a/invitations/inv-pending",
      create: `spaces/space-a/invitations/new-${role}`,
      update: "spaces/space-a/invitations/inv-pending",
      delete: "spaces/space-a/invitations/inv-pending",
    },
    medication: {
      read: `spaces/space-a/medications/${MEDICATION_ID}`,
      create: `spaces/space-a/medications/new-${role}`,
      update: `spaces/space-a/medications/${MEDICATION_ID}`,
      delete: `spaces/space-a/medications/${MEDICATION_ID}`,
    },
    dose: {
      read: `spaces/space-a/doses/${DOSE_ID}`,
      create: `spaces/space-a/doses/new-${role}`,
      update: `spaces/space-a/doses/${DOSE_ID}`,
      delete: `spaces/space-a/doses/${DOSE_ID}`,
    },
    task: {
      read: `spaces/space-a/tasks/${TASK_ID}`,
      create: `spaces/space-a/tasks/new-${role}`,
      update: `spaces/space-a/tasks/${TASK_ID}`,
      delete: `spaces/space-a/tasks/${TASK_ID}`,
    },
    appointment: {
      read: `spaces/space-a/appointments/${APPOINTMENT_ID}`,
      create: `spaces/space-a/appointments/new-${role}`,
      update: `spaces/space-a/appointments/${APPOINTMENT_ID}`,
      delete: `spaces/space-a/appointments/${APPOINTMENT_ID}`,
    },
    healthRecord: {
      read: `spaces/space-a/healthRecords/${HEALTH_RECORD_ID}`,
      create: `spaces/space-a/healthRecords/new-${role}`,
      update: `spaces/space-a/healthRecords/${HEALTH_RECORD_ID}`,
      delete: `spaces/space-a/healthRecords/${HEALTH_RECORD_ID}`,
    },
    audit: {
      read: "spaces/space-a/audit/audit-1",
      create: `spaces/space-a/audit/new-${role}`,
      update: "spaces/space-a/audit/audit-1",
      delete: "spaces/space-a/audit/audit-1",
    },
    invitationSecret: {
      read: "invitationSecrets/inv-pending",
      create: `invitationSecrets/new-${role}`,
      update: "invitationSecrets/inv-pending",
      delete: "invitationSecrets/inv-pending",
    },
  };
}

const CREATE_PAYLOADS = {
  users: (role) => ({
    fullName: "New User",
    email: `new-${role}@example.test`,
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
  }),
  mirror: () => ({
    spaceId: "new-space",
    spaceName: "New Space",
    role: "admin",
    joinedAt: FIXED_TIME,
  }),
  space: (role) => ({
    name: "New Space",
    createdByUid: `u-${role}`,
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
  }),
  member: () => ({
    role: "caregiver",
    status: "active",
    displayName: "New Member",
    joinedAt: FIXED_TIME,
  }),
  recipient: () => ({
    fullName: "New Recipient",
    timeZone: "Africa/Casablanca",
    relationships: {},
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
  }),
  invitation: () => ({
    email: "new.invite@example.test",
    role: "caregiver",
    status: "pending",
    invitedByUid: "u-admin",
    expiresAt: FIXED_TIME,
    createdAt: FIXED_TIME,
  }),
  medication: (role) => {
    const member = MEMBERS[role];
    return makeMedication({
      createdByUid: member ? member.uid : "u-anon",
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    });
  },
  dose: () => makeDose(),
  task: (role) => {
    const member = MEMBERS[role];
    return makeTask({
      createdByUid: member ? member.uid : "u-anon",
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    });
  },
  appointment: (role) => {
    const member = MEMBERS[role];
    return makeAppointment({
      createdByUid: member ? member.uid : "u-anon",
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    });
  },
  healthRecord: (role) => {
    const member = MEMBERS[role];
    const uid = member ? member.uid : "u-anon";
    const fileId = `new-${role.replaceAll("_", "-")}`;
    return makeHealthRecord({
      files: [
        makeHealthFile({
          fileId,
          storagePath: `spaces/space-a/files/${fileId}`,
          uploadedByUid: uid,
          uploadedAt: Timestamp.fromDate(new Date()),
        }),
      ],
      createdByUid: uid,
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    });
  },
  audit: () => ({
    action: "fake.event",
    actorUid: "u-admin",
    entityType: "space",
    entityId: "space-a",
    createdAt: FIXED_TIME,
  }),
  invitationSecret: () => ({
    spaceId: "space-a",
    email: "new.invite@example.test",
    tokenHash: "fake-hash",
  }),
};

const UPDATE_PAYLOADS = {
  users: { fullName: "Matrix Updated", updatedAt: serverTimestamp() },
  mirror: { spaceName: "Matrix Updated" },
  space: { name: "Matrix Updated", updatedAt: serverTimestamp() },
  member: { role: "admin" },
  recipient: { fullName: "Matrix Updated", updatedAt: serverTimestamp() },
  invitation: { status: "revoked" },
  medication: makeMedication({
    name: "Matrix Updated",
    updatedAt: serverTimestamp(),
  }),
  dose: { status: "taken" },
  task: { title: "Matrix updated task", updatedAt: serverTimestamp() },
  appointment: { title: "Matrix updated appointment", updatedAt: serverTimestamp() },
  healthRecord: { title: "Matrix updated record", updatedAt: serverTimestamp() },
  audit: { action: "matrix.updated" },
  invitationSecret: { tokenHash: "matrix-updated" },
};

async function attempt(operation) {
  try {
    await operation();
    return { allowed: true, code: null };
  } catch (error) {
    return { allowed: false, code: error?.code ?? null };
  }
}

test("access matrix: every Task 3b path x role x operation matches DATABASE.md section 5", async () => {
  for (const role of ROLE_NAMES) {
    // Fresh fixture per role; paths inside a role write to distinct documents
    // (and only admin/owner updates are allowed), so one reset per role works.
    await resetFirestore();
    const db = contextFor(role).firestore();
    const targets = targetsFor(role);

    for (const pathKey of Object.keys(EXPECTED)) {
      for (const op of ["read", "create", "update", "delete"]) {
        const expected = EXPECTED[pathKey][role][op];
        const path = targets[pathKey][op];

        let result;
        if (op === "read") {
          result = await attempt(() => getDoc(doc(db, path)));
        } else if (op === "create") {
          result = await attempt(() => setDoc(doc(db, path), CREATE_PAYLOADS[pathKey](role)));
        } else if (op === "update") {
          result = await attempt(() => updateDoc(doc(db, path), UPDATE_PAYLOADS[pathKey]));
        } else {
          result = await attempt(() => deleteDoc(doc(db, path)));
        }

        assert.equal(
          result.allowed,
          expected,
          `Access mismatch: path=${pathKey} role=${role} op=${op} path=${path} ` +
            `expected=${expected ? "allowed" : "denied"} got=` +
            `${result.allowed ? "allowed" : `denied (${result.code})`}`,
        );

        if (!expected) {
          assert.equal(
            result.code,
            "permission-denied",
            `Denied cell should fail with permission-denied: path=${pathKey} role=${role} op=${op} code=${result.code}`,
          );
        }
      }
    }
  }
});
