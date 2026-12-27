import { getApps, initializeApp } from "firebase-admin/app";
import {
  Firestore,
  Timestamp,
  getFirestore,
} from "firebase-admin/firestore";
import { logger } from "firebase-functions/logger";
import { onSchedule } from "firebase-functions/v2/scheduler";
import {
  DoseSchedule,
  GENERATION_WINDOW_DAYS,
  doseDocumentId,
  isValidLocalTime,
  isValidWeekday,
  occurrencesForSchedule,
  resolveRecipientTimeZone,
} from "./dose_schedule";

const CANDIDATE_CHUNK_SIZE = 200;

interface ParsedMedication {
  id: string;
  recipientId: string;
  name: string;
  prescribedDosage: string;
  caregiverUids: string[];
  startDate?: Date;
  endDate?: Date;
  schedules: DoseSchedule[];
}

interface DoseDocumentData {
  medicationId: string;
  scheduleId: string;
  recipientId: string;
  medicationName: string;
  prescribedDosage: string;
  caregiverUids: string[];
  scheduledAt: Timestamp;
  localDate: string;
  status: "pending";
}

export interface GenerateDosesSummary {
  spaces: number;
  created: number;
  existing: number;
  skippedMedications: number;
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function isNonEmptyString(value: unknown): value is string {
  return typeof value === "string" && value.trim().length > 0;
}

function parseDate(value: unknown): Date | null {
  if (value instanceof Timestamp || value instanceof Date) {
    const date = value instanceof Timestamp ? value.toDate() : value;
    return Number.isNaN(date.getTime()) ? null : date;
  }
  return null;
}

function parseOptionalDate(value: unknown): { ok: boolean; date?: Date } {
  if (value === undefined || value === null) {
    return { ok: true };
  }
  const date = parseDate(value);
  return date ? { ok: true, date } : { ok: false };
}

function parseStringList(value: unknown): string[] | null {
  if (
    !Array.isArray(value) ||
    value.length < 1 ||
    value.length > 5 ||
    !value.every((item) => isNonEmptyString(item))
  ) {
    return null;
  }
  return [...value];
}

function parseSchedule(value: unknown): DoseSchedule | null {
  if (!isRecord(value)) {
    return null;
  }
  const { id, localTime, recurrenceType, active } = value;
  if (
    !isNonEmptyString(id) ||
    id.length > 128 ||
    id.includes("/") ||
    !isValidLocalTime(localTime) ||
    (recurrenceType !== "daily" && recurrenceType !== "weekdays") ||
    typeof active !== "boolean"
  ) {
    return null;
  }

  const startDate = parseDate(value.startDate);
  const endDateResult = parseOptionalDate(value.endDate);
  if (!startDate || !endDateResult.ok) {
    return null;
  }
  if (
    endDateResult.date &&
    endDateResult.date.getTime() < startDate.getTime()
  ) {
    return null;
  }

  let weekdays: number[] = [];
  if (recurrenceType === "weekdays") {
    const rawWeekdays = value.weekdays;
    if (
      !Array.isArray(rawWeekdays) ||
      rawWeekdays.length < 1 ||
      rawWeekdays.length > 7 ||
      !rawWeekdays.every((day) => isValidWeekday(day)) ||
      new Set(rawWeekdays).size !== rawWeekdays.length
    ) {
      return null;
    }
    weekdays = [...rawWeekdays];
  }

  return {
    id,
    localTime,
    recurrenceType,
    weekdays,
    startDate,
    endDate: endDateResult.date,
    active,
  };
}

function parseMedication(
  id: string,
  data: Record<string, unknown>,
): ParsedMedication | null {
  const {
    recipientId,
    name,
    prescribedDosage,
    status,
    caregiverUids,
    schedules,
  } = data;
  if (
    status !== "active" ||
    !isNonEmptyString(recipientId) ||
    recipientId.includes("/") ||
    !isNonEmptyString(name) ||
    !isNonEmptyString(prescribedDosage) ||
    !Array.isArray(schedules)
  ) {
    return null;
  }

  const parsedCaregivers = parseStringList(caregiverUids);
  if (!parsedCaregivers) {
    return null;
  }
  const startResult = parseOptionalDate(data.startDate);
  const endResult = parseOptionalDate(data.endDate);
  if (!startResult.ok || !endResult.ok) {
    return null;
  }
  if (
    startResult.date &&
    endResult.date &&
    endResult.date.getTime() < startResult.date.getTime()
  ) {
    return null;
  }

  const parsedSchedules: DoseSchedule[] = [];
  for (const rawSchedule of schedules) {
    const schedule = parseSchedule(rawSchedule);
    if (schedule) {
      parsedSchedules.push(schedule);
    }
  }

  return {
    id,
    recipientId,
    name,
    prescribedDosage,
    caregiverUids: parsedCaregivers,
    startDate: startResult.date,
    endDate: endResult.date,
    schedules: parsedSchedules,
  };
}

function isAlreadyExistsError(error: unknown): boolean {
  if (error === null || typeof error !== "object") {
    return false;
  }
  const code = (error as { code?: unknown }).code;
  return code === 6 || code === "already-exists";
}

async function readRecipientTimeZones(
  db: Firestore,
  spaceId: string,
): Promise<Map<string, string>> {
  const snap = await db.collection(`spaces/${spaceId}/recipients`).get();
  const timeZones = new Map<string, string>();
  for (const recipient of snap.docs) {
    timeZones.set(
      recipient.id,
      resolveRecipientTimeZone(recipient.get("timeZone")),
    );
  }
  return timeZones;
}

async function createMissingDoses(
  db: Firestore,
  spaceId: string,
  candidates: Map<string, DoseDocumentData>,
): Promise<{ created: number; existing: number }> {
  const entries = Array.from(candidates.entries());
  let created = 0;
  let existing = 0;

  for (let offset = 0; offset < entries.length; offset += CANDIDATE_CHUNK_SIZE) {
    const chunk = entries.slice(offset, offset + CANDIDATE_CHUNK_SIZE);
    const refs = chunk.map(([doseId]) =>
      db.collection(`spaces/${spaceId}/doses`).doc(doseId),
    );
    const snapshots = await db.getAll(...refs);
    const missing: { ref: (typeof refs)[number]; data: DoseDocumentData }[] = [];

    snapshots.forEach((snapshot, index) => {
      if (snapshot.exists) {
        existing += 1;
      } else {
        const [, data] = chunk[index];
        missing.push({ ref: snapshot.ref, data });
      }
    });

    if (missing.length === 0) {
      continue;
    }

    const batch = db.batch();
    for (const item of missing) {
      batch.create(item.ref, item.data);
    }
    try {
      await batch.commit();
      created += missing.length;
    } catch (error) {
      if (!isAlreadyExistsError(error)) {
        throw error;
      }
      // A concurrent run created at least one dose between the read and the
      // batch. Create each remaining dose individually and count duplicates
      // as existing so reruns stay idempotent.
      for (const item of missing) {
        try {
          await item.ref.create(item.data);
          created += 1;
        } catch (createError) {
          if (isAlreadyExistsError(createError)) {
            existing += 1;
          } else {
            throw createError;
          }
        }
      }
    }
  }

  return { created, existing };
}

export async function runGenerateDoses(
  db: Firestore,
  now: Date,
): Promise<GenerateDosesSummary> {
  const summary: GenerateDosesSummary = {
    spaces: 0,
    created: 0,
    existing: 0,
    skippedMedications: 0,
  };

  const spacesSnap = await db.collection("spaces").get();
  for (const spaceDoc of spacesSnap.docs) {
    summary.spaces += 1;
    const spaceId = spaceDoc.id;
    const [recipients, medicationsSnap] = await Promise.all([
      readRecipientTimeZones(db, spaceId),
      db
        .collection(`spaces/${spaceId}/medications`)
        .where("status", "==", "active")
        .get(),
    ]);

    const candidates = new Map<string, DoseDocumentData>();
    for (const medicationDoc of medicationsSnap.docs) {
      const data = medicationDoc.data();
      if (!isRecord(data)) {
        summary.skippedMedications += 1;
        continue;
      }
      const medication = parseMedication(medicationDoc.id, data);
      if (!medication) {
        summary.skippedMedications += 1;
        continue;
      }

      const timeZone =
        recipients.get(medication.recipientId) ??
        resolveRecipientTimeZone(undefined);
      for (const schedule of medication.schedules) {
        const occurrences = occurrencesForSchedule({
          schedule,
          timeZone,
          now,
          days: GENERATION_WINDOW_DAYS,
          medicationStartDate: medication.startDate,
          medicationEndDate: medication.endDate,
        });
        for (const occurrence of occurrences) {
          const doseId = doseDocumentId(
            medication.id,
            occurrence.scheduleId,
            occurrence.scheduledAt,
          );
          if (!candidates.has(doseId)) {
            candidates.set(doseId, {
              medicationId: medication.id,
              scheduleId: occurrence.scheduleId,
              recipientId: medication.recipientId,
              medicationName: medication.name,
              prescribedDosage: medication.prescribedDosage,
              caregiverUids: [...medication.caregiverUids],
              scheduledAt: Timestamp.fromDate(occurrence.scheduledAt),
              localDate: occurrence.localDate,
              status: "pending",
            });
          }
        }
      }
    }

    const { created, existing } = await createMissingDoses(
      db,
      spaceId,
      candidates,
    );
    summary.created += created;
    summary.existing += existing;
  }

  return summary;
}

function resolveNow(scheduleTime: string): Date {
  const parsed = new Date(scheduleTime);
  return Number.isNaN(parsed.getTime()) ? new Date() : parsed;
}

/**
 * Creates up to seven days of pending doses for every active medication and
 * active schedule. Dose ids are deterministic, so reruns never duplicate or
 * overwrite existing dose history. Logs contain counts only, never medication
 * or personal details.
 */
export const generateDoses = onSchedule(
  { schedule: "0 * * * *", timeZone: "UTC" },
  async (event) => {
    if (getApps().length === 0) {
      initializeApp();
    }
    const db = getFirestore();
    const summary = await runGenerateDoses(db, resolveNow(event.scheduleTime));
    logger.info("generateDoses completed", summary);
  },
);
