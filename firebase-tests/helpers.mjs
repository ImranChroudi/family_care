import { readFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from "@firebase/rules-unit-testing";
import {
  Timestamp,
  doc,
  getDoc,
  getDocs,
  collection,
  setDoc,
  updateDoc,
  deleteDoc,
  writeBatch,
} from "firebase/firestore";

const here = dirname(fileURLToPath(import.meta.url));
const repoRoot = resolve(here, "..");

export const PROJECT_ID = "demo-familycare";
export const SPACE_A = "space-a";
export const SPACE_B = "space-b";
export const FIXED_TIME = Timestamp.fromDate(new Date("2026-01-01T10:00:00Z"));

export const MEMBERS = {
  admin: { uid: "u-admin", role: "admin", status: "active", spaceId: SPACE_A },
  caregiver: { uid: "u-caregiver", role: "caregiver", status: "active", spaceId: SPACE_A },
  care_recipient: { uid: "u-recipient", role: "care_recipient", status: "active", spaceId: SPACE_A },
  suspended: { uid: "u-suspended", role: "caregiver", status: "suspended", spaceId: SPACE_A },
  removed: { uid: "u-removed", role: "caregiver", status: "removed", spaceId: SPACE_A },
  outsider: { uid: "u-outsider", role: "admin", status: "active", spaceId: SPACE_B },
};

export const ROLE_NAMES = [
  "admin",
  "caregiver",
  "care_recipient",
  "suspended",
  "removed",
  "outsider",
  "signed_out",
];

export const testEnv = await initializeTestEnvironment({
  projectId: PROJECT_ID,
  firestore: {
    host: "127.0.0.1",
    port: 8080,
    rules: readFileSync(resolve(repoRoot, "firestore.rules"), "utf8"),
  },
  storage: {
    host: "127.0.0.1",
    port: 9199,
    rules: readFileSync(resolve(repoRoot, "storage.rules"), "utf8"),
  },
});

export function contextFor(role) {
  if (role === "signed_out") {
    return testEnv.unauthenticatedContext();
  }
  const member = MEMBERS[role];
  if (!member) {
    throw new Error(`Unknown role: ${role}`);
  }
  return testEnv.authenticatedContext(member.uid);
}

export function dbFor(role) {
  return contextFor(role).firestore();
}

function buildFixture() {
  const docs = [];
  const add = (path, data) => docs.push([path, data]);

  for (const [role, member] of Object.entries(MEMBERS)) {
    const fullName = `Fictional ${role}`;
    const email = `${member.uid}@example.test`;
    add(`users/${member.uid}`, {
      fullName,
      email,
      createdAt: FIXED_TIME,
      updatedAt: FIXED_TIME,
    });
    add(`users/${member.uid}/spaces/${member.spaceId}`, {
      spaceId: member.spaceId,
      spaceName: member.spaceId === SPACE_A ? "Space A" : "Space B",
      role: member.role,
      joinedAt: FIXED_TIME,
    });
    add(`spaces/${member.spaceId}/members/${member.uid}`, {
      role: member.role,
      status: member.status,
      displayName: fullName,
      joinedAt: FIXED_TIME,
    });
  }

  add(`spaces/${SPACE_A}`, {
    name: "Space A",
    createdByUid: "u-admin",
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
  });
  add(`spaces/${SPACE_B}`, {
    name: "Space B",
    createdByUid: "u-outsider",
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
  });

  add(`spaces/${SPACE_A}/recipients/rec-a`, {
    fullName: "Recipient A",
    timeZone: "Africa/Casablanca",
    linkedUid: "u-recipient",
    relationships: { "u-admin": "Dad" },
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
  });
  add(`spaces/${SPACE_B}/recipients/rec-b`, {
    fullName: "Recipient B",
    timeZone: "Africa/Casablanca",
    relationships: { "u-outsider": "Mom" },
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
  });

  add(`spaces/${SPACE_A}/invitations/inv-pending`, {
    email: "new.member@example.test",
    role: "caregiver",
    status: "pending",
    invitedByUid: "u-admin",
    expiresAt: Timestamp.fromDate(new Date("2027-01-01T10:00:00Z")),
    createdAt: FIXED_TIME,
  });
  add(`spaces/${SPACE_A}/invitations/inv-accepted`, {
    email: "accepted@example.test",
    role: "caregiver",
    status: "accepted",
    invitedByUid: "u-admin",
    expiresAt: Timestamp.fromDate(new Date("2027-01-01T10:00:00Z")),
    acceptedAt: FIXED_TIME,
    createdAt: FIXED_TIME,
  });
  add(`spaces/${SPACE_A}/invitations/inv-expired`, {
    email: "expired@example.test",
    role: "caregiver",
    status: "expired",
    invitedByUid: "u-admin",
    expiresAt: FIXED_TIME,
    createdAt: FIXED_TIME,
  });
  add(`spaces/${SPACE_A}/invitations/inv-revoked`, {
    email: "revoked@example.test",
    role: "caregiver",
    status: "revoked",
    invitedByUid: "u-admin",
    expiresAt: Timestamp.fromDate(new Date("2027-01-01T10:00:00Z")),
    createdAt: FIXED_TIME,
  });

  add(`spaces/${SPACE_A}/audit/audit-1`, {
    action: "space.created",
    actorUid: "u-admin",
    entityType: "space",
    entityId: SPACE_A,
    createdAt: FIXED_TIME,
  });

  add("invitationSecrets/inv-pending", {
    spaceId: SPACE_A,
    email: "new.member@example.test",
    tokenHash: "fictional-token-hash",
  });

  return docs;
}

export async function seedFirestore() {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const docs = buildFixture();
    while (docs.length > 0) {
      const chunk = docs.splice(0, 400);
      const batch = writeBatch(db);
      for (const [path, data] of chunk) {
        batch.set(doc(db, path), data);
      }
      await batch.commit();
    }
  });
}

export async function resetFirestore() {
  await testEnv.clearFirestore();
  await seedFirestore();
}

export {
  assertFails,
  assertSucceeds,
  doc,
  getDoc,
  getDocs,
  collection,
  setDoc,
  updateDoc,
  deleteDoc,
};
