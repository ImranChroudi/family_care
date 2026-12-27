import { getApps, initializeApp } from "firebase-admin/app";
import {
  Firestore,
  Timestamp,
  getFirestore,
} from "firebase-admin/firestore";
import { logger } from "firebase-functions/logger";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { MISSED_DOSE_GRACE_PERIOD_MS } from "./dose_schedule";

export interface MarkMissedDosesSummary {
  spaces: number;
  markedUnconfirmed: number;
  skippedChanged: number;
}

export async function runMarkMissedDoses(
  db: Firestore,
  now: Date,
): Promise<MarkMissedDosesSummary> {
  const summary: MarkMissedDosesSummary = {
    spaces: 0,
    markedUnconfirmed: 0,
    skippedChanged: 0,
  };
  const cutoff = Timestamp.fromMillis(
    now.getTime() - MISSED_DOSE_GRACE_PERIOD_MS,
  );

  const spacesSnap = await db.collection("spaces").get();
  for (const spaceDoc of spacesSnap.docs) {
    summary.spaces += 1;
    const pendingSnap = await db
      .collection(`spaces/${spaceDoc.id}/doses`)
      .where("status", "==", "pending")
      .where("scheduledAt", "<=", cutoff)
      .get();

    for (const doseDoc of pendingSnap.docs) {
      // Re-read in a transaction so a concurrent confirmDose can never be
      // overwritten with "unconfirmed" after this query returned.
      const marked = await db.runTransaction(async (transaction) => {
        const current = await transaction.get(doseDoc.ref);
        if (!current.exists || current.get("status") !== "pending") {
          return false;
        }
        transaction.update(doseDoc.ref, { status: "unconfirmed" });
        return true;
      });

      if (marked) {
        summary.markedUnconfirmed += 1;
      } else {
        summary.skippedChanged += 1;
      }
    }
  }

  return summary;
}

function resolveNow(scheduleTime: string): Date {
  const parsed = new Date(scheduleTime);
  return Number.isNaN(parsed.getTime()) ? new Date() : parsed;
}

/**
 * Moves pending doses older than the approved two-hour grace period to
 * "unconfirmed". Taken and already unconfirmed doses are never touched, and a
 * dose without a confirmation is never treated as taken.
 */
export const markMissedDoses = onSchedule(
  { schedule: "*/15 * * * *", timeZone: "UTC" },
  async (event) => {
    if (getApps().length === 0) {
      initializeApp();
    }
    const db = getFirestore();
    const summary = await runMarkMissedDoses(
      db,
      resolveNow(event.scheduleTime),
    );
    logger.info("markMissedDoses completed", summary);
  },
);
