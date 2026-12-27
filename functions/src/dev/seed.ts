import { getApps, initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { Timestamp, getFirestore } from "firebase-admin/firestore";

const PROJECT_ID = "demo-familycare";
const SEED_PASSWORD = "SeedPassword123!";

const SEED_TIME = Timestamp.fromDate(new Date("2026-01-01T10:00:00Z"));

const ADMIN_UID = "seed-sara-admin";
const CAREGIVER_UID = "seed-omar-caregiver";
const RECIPIENT_UID = "seed-youssef-recipient";
const SPACE_ID = "seed-space-family";
const RECIPIENT_ID = "seed-recipient-youssef";
const AUDIT_ID = "seed-audit-space-created";
const TASK_ID = "seed-task-pickup";
const MEDICATION_ID = "seed-med-example";
const MORNING_SCHEDULE_ID = "seed-sched-morning";
const EVENING_SCHEDULE_ID = "seed-sched-evening";
const TAKEN_DOSE_ID = `${MEDICATION_ID}_${MORNING_SCHEDULE_ID}_202601010700`;
const PENDING_DOSE_ID = `${MEDICATION_ID}_${EVENING_SCHEDULE_ID}_202601011900`;
const UNCONFIRMED_DOSE_ID = `${MEDICATION_ID}_${MORNING_SCHEDULE_ID}_202512310700`;
const SEED_CONFIRMED_TIME = Timestamp.fromDate(
  new Date("2026-01-01T07:05:00Z"),
);

/**
 * Refuses to run unless both emulator host variables are present, so the
 * seed script can never touch a real Firebase project.
 */
export function assertEmulatorEnvironment(
  env: NodeJS.ProcessEnv = process.env,
): void {
  if (!env.FIRESTORE_EMULATOR_HOST || !env.FIREBASE_AUTH_EMULATOR_HOST) {
    throw new Error(
      "Refusing to seed: FIRESTORE_EMULATOR_HOST and " +
        "FIREBASE_AUTH_EMULATOR_HOST must both be set. The seed script only " +
        "runs against the Local Emulator Suite.",
    );
  }
}

async function ensureEmulatorUser(
  uid: string,
  email: string,
  displayName: string,
): Promise<void> {
  const auth = getAuth();
  try {
    await auth.updateUser(uid, {
      email,
      displayName,
      emailVerified: true,
      password: SEED_PASSWORD,
    });
  } catch (error) {
    const code = (error as { code?: string }).code;
    if (code !== "auth/user-not-found") {
      throw error;
    }
    await auth.createUser({
      uid,
      email,
      displayName,
      emailVerified: true,
      password: SEED_PASSWORD,
    });
  }
}

export async function seed(): Promise<void> {
  assertEmulatorEnvironment();

  if (getApps().length === 0) {
    initializeApp({ projectId: PROJECT_ID });
  }

  const db = getFirestore();
  const batch = db.batch();

  await ensureEmulatorUser(ADMIN_UID, "sara.admin@example.test", "Sara Bennani");
  await ensureEmulatorUser(
    CAREGIVER_UID,
    "omar.caregiver@example.test",
    "Omar Bennani",
  );
  await ensureEmulatorUser(
    RECIPIENT_UID,
    "youssef.recipient@example.test",
    "Youssef Bennani",
  );

  // Private profiles.
  batch.set(db.doc(`users/${ADMIN_UID}`), {
    fullName: "Sara Bennani",
    email: "sara.admin@example.test",
    createdAt: SEED_TIME,
    updatedAt: SEED_TIME,
  });
  batch.set(db.doc(`users/${CAREGIVER_UID}`), {
    fullName: "Omar Bennani",
    email: "omar.caregiver@example.test",
    createdAt: SEED_TIME,
    updatedAt: SEED_TIME,
  });
  batch.set(db.doc(`users/${RECIPIENT_UID}`), {
    fullName: "Youssef Bennani",
    email: "youssef.recipient@example.test",
    createdAt: SEED_TIME,
    updatedAt: SEED_TIME,
  });

  // One fictional care space.
  batch.set(db.doc(`spaces/${SPACE_ID}`), {
    name: "Family of Youssef",
    createdByUid: ADMIN_UID,
    createdAt: SEED_TIME,
    updatedAt: SEED_TIME,
  });

  batch.set(db.doc(`spaces/${SPACE_ID}/members/${ADMIN_UID}`), {
    role: "admin",
    status: "active",
    displayName: "Sara Bennani",
    joinedAt: SEED_TIME,
  });
  batch.set(db.doc(`spaces/${SPACE_ID}/members/${CAREGIVER_UID}`), {
    role: "caregiver",
    status: "active",
    displayName: "Omar Bennani",
    joinedAt: SEED_TIME,
  });
  batch.set(db.doc(`spaces/${SPACE_ID}/members/${RECIPIENT_UID}`), {
    role: "care_recipient",
    status: "active",
    displayName: "Youssef Bennani",
    joinedAt: SEED_TIME,
  });

  batch.set(db.doc(`spaces/${SPACE_ID}/recipients/${RECIPIENT_ID}`), {
    fullName: "Youssef Bennani",
    timeZone: "Africa/Casablanca",
    linkedUid: RECIPIENT_UID,
    relationships: {
      [ADMIN_UID]: "Dad",
      [CAREGIVER_UID]: "Dad",
    },
    createdAt: SEED_TIME,
    updatedAt: SEED_TIME,
  });

  batch.set(db.doc(`users/${ADMIN_UID}/spaces/${SPACE_ID}`), {
    spaceId: SPACE_ID,
    spaceName: "Family of Youssef",
    role: "admin",
    joinedAt: SEED_TIME,
  });
  batch.set(db.doc(`users/${CAREGIVER_UID}/spaces/${SPACE_ID}`), {
    spaceId: SPACE_ID,
    spaceName: "Family of Youssef",
    role: "caregiver",
    joinedAt: SEED_TIME,
  });
  batch.set(db.doc(`users/${RECIPIENT_UID}/spaces/${SPACE_ID}`), {
    spaceId: SPACE_ID,
    spaceName: "Family of Youssef",
    role: "care_recipient",
    joinedAt: SEED_TIME,
  });

  batch.set(db.doc(`spaces/${SPACE_ID}/audit/${AUDIT_ID}`), {
    action: "space.created",
    actorUid: ADMIN_UID,
    entityType: "space",
    entityId: SPACE_ID,
    createdAt: SEED_TIME,
  });

  // Fictional shared family task for the Family page.
  batch.set(db.doc(`spaces/${SPACE_ID}/tasks/${TASK_ID}`), {
    title: "Pick up the fictional prescription",
    assignedToUid: CAREGIVER_UID,
    dueAt: Timestamp.fromDate(new Date("2026-01-02T23:59:00Z")),
    status: "open",
    createdByUid: ADMIN_UID,
    createdAt: SEED_TIME,
    updatedAt: SEED_TIME,
  });

  // Fictional medication with its embedded schedules (one daily, one weekday).
  batch.set(db.doc(`spaces/${SPACE_ID}/medications/${MEDICATION_ID}`), {
    recipientId: RECIPIENT_ID,
    name: "Fictional Example Tablet",
    prescribedDosage: "1 tablet (fictional)",
    instructions:
      "Fictional seed instruction: take exactly as written on the prescription.",
    status: "active",
    caregiverUids: [ADMIN_UID, CAREGIVER_UID],
    schedules: [
      {
        id: MORNING_SCHEDULE_ID,
        localTime: "08:00",
        recurrenceType: "daily",
        startDate: SEED_TIME,
        active: true,
      },
      {
        id: EVENING_SCHEDULE_ID,
        localTime: "20:00",
        recurrenceType: "weekdays",
        weekdays: [1, 2, 3, 4, 5],
        startDate: SEED_TIME,
        active: true,
      },
    ],
    createdByUid: ADMIN_UID,
    createdAt: SEED_TIME,
    updatedAt: SEED_TIME,
  });

  // Fictional doses showing pending, taken, and unconfirmed states.
  batch.set(db.doc(`spaces/${SPACE_ID}/doses/${TAKEN_DOSE_ID}`), {
    medicationId: MEDICATION_ID,
    scheduleId: MORNING_SCHEDULE_ID,
    recipientId: RECIPIENT_ID,
    medicationName: "Fictional Example Tablet",
    prescribedDosage: "1 tablet (fictional)",
    caregiverUids: [ADMIN_UID, CAREGIVER_UID],
    scheduledAt: Timestamp.fromDate(new Date("2026-01-01T07:00:00Z")),
    localDate: "2026-01-01",
    status: "taken",
    confirmedByUid: CAREGIVER_UID,
    confirmedAt: SEED_CONFIRMED_TIME,
  });
  batch.set(db.doc(`spaces/${SPACE_ID}/doses/${PENDING_DOSE_ID}`), {
    medicationId: MEDICATION_ID,
    scheduleId: EVENING_SCHEDULE_ID,
    recipientId: RECIPIENT_ID,
    medicationName: "Fictional Example Tablet",
    prescribedDosage: "1 tablet (fictional)",
    caregiverUids: [ADMIN_UID, CAREGIVER_UID],
    scheduledAt: Timestamp.fromDate(new Date("2026-01-01T19:00:00Z")),
    localDate: "2026-01-01",
    status: "pending",
  });
  batch.set(db.doc(`spaces/${SPACE_ID}/doses/${UNCONFIRMED_DOSE_ID}`), {
    medicationId: MEDICATION_ID,
    scheduleId: MORNING_SCHEDULE_ID,
    recipientId: RECIPIENT_ID,
    medicationName: "Fictional Example Tablet",
    prescribedDosage: "1 tablet (fictional)",
    caregiverUids: [ADMIN_UID, CAREGIVER_UID],
    scheduledAt: Timestamp.fromDate(new Date("2025-12-31T07:00:00Z")),
    localDate: "2025-12-31",
    status: "unconfirmed",
  });

  await batch.commit();

  // Do not print account emails or passwords, even fictional ones; see README
  // for the seed accounts.
  console.log(
    "Seeded fictional emulator data: 3 Auth users, 1 care space, " +
      "1 task, 1 medication, 3 doses.",
  );
  console.log(`Space: spaces/${SPACE_ID}`);
}

if (require.main === module) {
  seed().catch((error: unknown) => {
    const message = error instanceof Error ? error.message : "Seed failed.";
    console.error(message);
    process.exit(1);
  });
}
