import { DateTime, IANAZone } from "luxon";

export const DEFAULT_RECIPIENT_TIME_ZONE = "Africa/Casablanca";
export const GENERATION_WINDOW_DAYS = 7;
export const MISSED_DOSE_GRACE_PERIOD_MS = 2 * 60 * 60 * 1000;

export type ScheduleRecurrenceType = "daily" | "weekdays";

export interface DoseSchedule {
  id: string;
  localTime: string;
  recurrenceType: ScheduleRecurrenceType;
  weekdays: number[];
  startDate: Date;
  endDate?: Date;
  active: boolean;
}

export interface DoseOccurrence {
  scheduleId: string;
  scheduledAt: Date;
  localDate: string;
}

export interface OccurrenceWindowInput {
  schedule: DoseSchedule;
  timeZone: string;
  now: Date;
  days?: number;
  medicationStartDate?: Date;
  medicationEndDate?: Date;
}

const LOCAL_TIME_PATTERN = /^([01][0-9]|2[0-3]):[0-5][0-9]$/;

export function isValidTimeZone(value: unknown): value is string {
  return (
    typeof value === "string" &&
    value.trim().length > 0 &&
    IANAZone.isValidZone(value.trim())
  );
}

export function resolveRecipientTimeZone(value: unknown): string {
  return isValidTimeZone(value) ? value.trim() : DEFAULT_RECIPIENT_TIME_ZONE;
}

export function isValidLocalTime(value: unknown): value is string {
  return typeof value === "string" && LOCAL_TIME_PATTERN.test(value);
}

export function isValidWeekday(value: unknown): value is number {
  return typeof value === "number" && Number.isInteger(value) && value >= 1 && value <= 7;
}

function parseLocalTime(value: string): { hour: number; minute: number } {
  const [hourText, minuteText] = value.split(":");
  return { hour: Number(hourText), minute: Number(minuteText) };
}

function isWithinDateBounds(
  scheduledAt: Date,
  lowerBound: Date | undefined,
  upperBound: Date | undefined,
): boolean {
  const instant = scheduledAt.getTime();
  if (lowerBound && instant < lowerBound.getTime()) {
    return false;
  }
  if (upperBound && instant > upperBound.getTime()) {
    return false;
  }
  return true;
}

/**
 * Returns the scheduled dose instants for one active schedule over the local
 * dates `[today, today + days - 1]` in the recipient's time zone. A local time
 * that falls in a DST gap is resolved by Luxon to the first valid local time
 * after the gap, and an ambiguous local time resolves to the later occurrence.
 * Schedule and medication start/end instants are inclusive bounds.
 */
export function occurrencesForSchedule(
  input: OccurrenceWindowInput,
): DoseOccurrence[] {
  const { schedule, medicationStartDate, medicationEndDate, now } = input;
  const days = input.days ?? GENERATION_WINDOW_DAYS;
  if (
    !schedule.active ||
    !isValidLocalTime(schedule.localTime) ||
    !isValidTimeZone(input.timeZone) ||
    days <= 0 ||
    Number.isNaN(schedule.startDate.getTime()) ||
    (schedule.endDate !== undefined &&
      Number.isNaN(schedule.endDate.getTime())) ||
    !Number.isFinite(now.getTime())
  ) {
    return [];
  }

  if (schedule.recurrenceType === "weekdays") {
    const weekdays = schedule.weekdays;
    if (
      weekdays.length === 0 ||
      !weekdays.every((day) => isValidWeekday(day)) ||
      new Set(weekdays).size !== weekdays.length
    ) {
      return [];
    }
  } else if (schedule.recurrenceType !== "daily") {
    return [];
  }

  const timeZone = input.timeZone.trim();
  const nowInZone = DateTime.fromMillis(now.getTime(), { zone: timeZone });
  if (!nowInZone.isValid) {
    return [];
  }

  const { hour, minute } = parseLocalTime(schedule.localTime);
  const localStartDate = nowInZone.toISODate();
  if (localStartDate === null) {
    return [];
  }

  const occurrences: DoseOccurrence[] = [];
  for (let offset = 0; offset < days; offset += 1) {
    const day = DateTime.fromISO(localStartDate, { zone: timeZone }).plus({
      days: offset,
    });
    if (!day.isValid) {
      continue;
    }
    if (
      schedule.recurrenceType === "weekdays" &&
      !schedule.weekdays.includes(day.weekday)
    ) {
      continue;
    }

    const occurrence = DateTime.fromObject(
      {
        year: day.year,
        month: day.month,
        day: day.day,
        hour,
        minute,
        second: 0,
        millisecond: 0,
      },
      { zone: timeZone },
    );
    if (!occurrence.isValid) {
      continue;
    }

    const scheduledAt = occurrence.toJSDate();
    if (!isWithinDateBounds(scheduledAt, schedule.startDate, schedule.endDate)) {
      continue;
    }
    if (
      !isWithinDateBounds(scheduledAt, medicationStartDate, medicationEndDate)
    ) {
      continue;
    }

    const localDate = occurrence.toISODate();
    if (localDate === null) {
      continue;
    }
    occurrences.push({
      scheduleId: schedule.id,
      scheduledAt,
      localDate,
    });
  }

  return occurrences;
}

export function doseDocumentId(
  medicationId: string,
  scheduleId: string,
  scheduledAt: Date,
): string {
  const utcStamp = DateTime.fromMillis(scheduledAt.getTime(), {
    zone: "utc",
  }).toFormat("yyyyMMddHHmm");
  return `${medicationId}_${scheduleId}_${utcStamp}`;
}
