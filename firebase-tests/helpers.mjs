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
export const MEDICATION_ID = "med-a";
export const DOSE_ID = "med-a_sched-morning_202601010700";
export const TASK_ID = "task-a";
export const APPOINTMENT_ID = "appt-a";
export const HEALTH_RECORD_ID = "record-a";

export function makeMedication(overrides = {}) {
  return {
    recipientId: "rec-a",
    name: "Fictional Example Tablet",
    prescribedDosage: "1 tablet (fictional)",
    instructions:
      "Fictional instruction: take exactly as written on the prescription.",
    startDate: FIXED_TIME,
    endDate: Timestamp.fromDate(new Date("2026-02-01T10:00:00Z")),
    photoPath: "spaces/space-a/photos/photo-1",
    status: "active",
    caregiverUids: ["u-admin", "u-caregiver"],
    schedules: [
      {
        id: "sched-morning",
        localTime: "08:00",
        recurrenceType: "daily",
        startDate: FIXED_TIME,
        active: true,
      },
      {
        id: "sched-evening",
        localTime: "20:30",
        recurrenceType: "weekdays",
        weekdays: [1, 2, 3, 4, 5],
        startDate: FIXED_TIME,
        endDate: Timestamp.fromDate(new Date("2026-02-01T10:00:00Z")),
        active: true,
      },
    ],
    createdByUid: "u-admin",
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
    ...overrides,
  };
}

export function makeDose(overrides = {}) {
  return {
    medicationId: MEDICATION_ID,
    scheduleId: "sched-morning",
    recipientId: "rec-a",
    medicationName: "Fictional Example Tablet",
    prescribedDosage: "1 tablet (fictional)",
    caregiverUids: ["u-admin", "u-caregiver"],
    scheduledAt: FIXED_TIME,
    localDate: "2026-01-01",
    status: "pending",
    ...overrides,
  };
}

export function makeTask(overrides = {}) {
  return {
    title: "Fictional family task",
    assignedToUid: "u-caregiver",
    dueAt: Timestamp.fromDate(new Date("2026-01-02T23:59:00Z")),
    status: "open",
    createdByUid: "u-admin",
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
    ...overrides,
  };
}

export function makeAppointment(overrides = {}) {
  return {
    recipientId: "rec-a",
    title: "Fictional appointment",
    clinicianName: "Dr. Fictional",
    location: "Fictional Clinic",
    notes: "Fictional note for the visit.",
    startsAt: Timestamp.fromDate(new Date("2026-01-03T09:30:00Z")),
    timeZone: "Africa/Casablanca",
    caregiverUids: ["u-admin", "u-caregiver"],
    status: "scheduled",
    createdByUid: "u-admin",
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
    ...overrides,
  };
}

export function makeHealthFile(overrides = {}) {
  return {
    fileId: "file-a",
    storagePath: `spaces/${SPACE_A}/files/file-a`,
    originalName: "fictional-scan.pdf",
    contentType: "application/pdf",
    sizeBytes: 1024,
    uploadedByUid: "u-admin",
    uploadedAt: FIXED_TIME,
    ...overrides,
  };
}

export function makeHealthRecord(overrides = {}) {
  return {
    recipientId: "rec-a",
    appointmentId: APPOINTMENT_ID,
    title: "Fictional document scan",
    category: "other",
    notes: "Fictional note for the record.",
    recordDate: FIXED_TIME,
    files: [makeHealthFile()],
    createdByUid: "u-admin",
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
    ...overrides,
  };
}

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

  add(`spaces/${SPACE_A}/medications/${MEDICATION_ID}`, makeMedication());
  add(`spaces/${SPACE_A}/doses/${DOSE_ID}`, makeDose());
  add(`spaces/${SPACE_A}/tasks/${TASK_ID}`, makeTask());
  add(
    `spaces/${SPACE_A}/appointments/${APPOINTMENT_ID}`,
    makeAppointment(),
  );
  add(
    `spaces/${SPACE_A}/healthRecords/${HEALTH_RECORD_ID}`,
    makeHealthRecord(),
  );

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
