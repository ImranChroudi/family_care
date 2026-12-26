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

  await batch.commit();

  // Do not print account emails or passwords, even fictional ones; see README
  // for the seed accounts.
  console.log("Seeded fictional emulator data: 3 Auth users, 1 care space.");
  console.log(`Space: spaces/${SPACE_ID}`);
}

if (require.main === module) {
  seed().catch((error: unknown) => {
    const message = error instanceof Error ? error.message : "Seed failed.";
    console.error(message);
    process.exit(1);
  });
}
