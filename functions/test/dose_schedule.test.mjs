import test from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
const {
  DEFAULT_RECIPIENT_TIME_ZONE,
  GENERATION_WINDOW_DAYS,
  MISSED_DOSE_GRACE_PERIOD_MS,
  doseDocumentId,
  occurrencesForSchedule,
  resolveRecipientTimeZone,
} = require("../lib/dose_schedule.js");

function dailySchedule(overrides = {}) {
  return {
    id: "sched-morning",
    localTime: "08:00",
    recurrenceType: "daily",
    weekdays: [],
    startDate: new Date("2025-12-31T00:00:00Z"),
    active: true,
    ...overrides,
  };
}

test("constants use seven local days, Casablanca fallback, and a two-hour grace period", () => {
  assert.equal(GENERATION_WINDOW_DAYS, 7);
  assert.equal(DEFAULT_RECIPIENT_TIME_ZONE, "Africa/Casablanca");
  assert.equal(MISSED_DOSE_GRACE_PERIOD_MS, 2 * 60 * 60 * 1000);
  assert.equal(resolveRecipientTimeZone("Europe/Paris"), "Europe/Paris");
  assert.equal(resolveRecipientTimeZone("Not/AZone"), "Africa/Casablanca");
  assert.equal(resolveRecipientTimeZone(undefined), "Africa/Casablanca");
});

test("daily recurrence creates seven local dates in the recipient time zone", () => {
  const occurrences = occurrencesForSchedule({
    schedule: dailySchedule(),
    timeZone: "Africa/Casablanca",
    now: new Date("2026-01-10T10:00:00Z"),
  });

  assert.equal(occurrences.length, 7);
  assert.deepEqual(
    occurrences.map((item) => item.localDate),
    [
      "2026-01-10",
      "2026-01-11",
      "2026-01-12",
      "2026-01-13",
      "2026-01-14",
      "2026-01-15",
      "2026-01-16",
    ],
  );
  // Casablanca is UTC+1 in January, so 08:00 local is 07:00 UTC.
  assert.ok(
    occurrences.every(
      (item) => item.scheduledAt.toISOString() === `${item.localDate}T07:00:00.000Z`,
    ),
  );
  assert.ok(occurrences.every((item) => item.scheduleId === "sched-morning"));
});

test("weekday recurrence only creates doses on selected weekdays", () => {
  const occurrences = occurrencesForSchedule({
    schedule: dailySchedule({
      id: "sched-weekday",
      localTime: "20:00",
      recurrenceType: "weekdays",
      weekdays: [1, 3, 5],
    }),
    timeZone: "Africa/Casablanca",
    now: new Date("2026-01-05T10:00:00Z"),
  });

  assert.deepEqual(
    occurrences.map((item) => item.localDate),
    ["2026-01-05", "2026-01-07", "2026-01-09"],
  );
  assert.ok(
    occurrences.every(
      (item) => item.scheduledAt.toISOString() === `${item.localDate}T19:00:00.000Z`,
    ),
  );
});

test("start dates, end dates, medication bounds, and inactive schedules are respected", () => {
  const now = new Date("2026-01-10T10:00:00Z");
  const base = {
    schedule: dailySchedule(),
    timeZone: "Africa/Casablanca",
    now,
  };

  assert.deepEqual(
    occurrencesForSchedule({
      ...base,
      schedule: dailySchedule({ active: false }),
    }),
    [],
  );

  const withEnd = occurrencesForSchedule({
    ...base,
    schedule: dailySchedule({ endDate: new Date("2026-01-12T07:00:00Z") }),
  });
  assert.deepEqual(
    withEnd.map((item) => item.localDate),
    ["2026-01-10", "2026-01-11", "2026-01-12"],
  );

  const beforeEnd = occurrencesForSchedule({
    ...base,
    schedule: dailySchedule({ endDate: new Date("2026-01-12T06:59:59Z") }),
  });
  assert.deepEqual(
    beforeEnd.map((item) => item.localDate),
    ["2026-01-10", "2026-01-11"],
  );

  const afterStart = occurrencesForSchedule({
    ...base,
    schedule: dailySchedule({ startDate: new Date("2026-01-11T07:00:00Z") }),
  });
  assert.deepEqual(
    afterStart.map((item) => item.localDate),
    [
      "2026-01-11",
      "2026-01-12",
      "2026-01-13",
      "2026-01-14",
      "2026-01-15",
      "2026-01-16",
    ],
  );

  const medicationBounded = occurrencesForSchedule({
    ...base,
    medicationStartDate: new Date("2026-01-11T00:00:00Z"),
    medicationEndDate: new Date("2026-01-13T23:59:59Z"),
  });
  assert.deepEqual(
    medicationBounded.map((item) => item.localDate),
    ["2026-01-11", "2026-01-12", "2026-01-13"],
  );
});

test("daylight-saving changes shift UTC instants while keeping local times", () => {
  const spring = occurrencesForSchedule({
    schedule: dailySchedule(),
    timeZone: "America/New_York",
    now: new Date("2026-03-07T12:00:00Z"),
  });

  assert.equal(spring.length, 7);
  const springByDate = new Map(
    spring.map((item) => [item.localDate, item.scheduledAt.toISOString()]),
  );
  // Before the March 8 spring-forward, 08:00 is EST (UTC-5); after, EDT (UTC-4).
  assert.equal(springByDate.get("2026-03-07"), "2026-03-07T13:00:00.000Z");
  assert.equal(springByDate.get("2026-03-08"), "2026-03-08T12:00:00.000Z");
  assert.equal(springByDate.get("2026-03-09"), "2026-03-09T12:00:00.000Z");

  const fall = occurrencesForSchedule({
    schedule: dailySchedule(),
    timeZone: "America/New_York",
    now: new Date("2026-10-31T12:00:00Z"),
  });
  const fallByDate = new Map(
    fall.map((item) => [item.localDate, item.scheduledAt.toISOString()]),
  );
  assert.equal(fallByDate.get("2026-10-31"), "2026-10-31T12:00:00.000Z");
  assert.equal(fallByDate.get("2026-11-01"), "2026-11-01T13:00:00.000Z");
  assert.equal(fallByDate.get("2026-11-02"), "2026-11-02T13:00:00.000Z");

  const gap = occurrencesForSchedule({
    schedule: dailySchedule({ localTime: "02:30" }),
    timeZone: "America/New_York",
    // 00:00 EST on March 8 is 05:00 UTC.
    now: new Date("2026-03-08T05:00:00Z"),
    days: 1,
  });
  assert.equal(gap.length, 1);
  // 02:30 does not exist on March 8; Luxon resolves it to 03:30 EDT.
  assert.equal(gap[0].scheduledAt.toISOString(), "2026-03-08T07:30:00.000Z");

  const repeated = occurrencesForSchedule({
    schedule: dailySchedule({ localTime: "01:30" }),
    timeZone: "America/New_York",
    // 01:00 EDT on November 1 is 05:00 UTC.
    now: new Date("2026-11-01T05:00:00Z"),
    days: 1,
  });
  assert.equal(repeated.length, 1);
  assert.equal(repeated[0].localDate, "2026-11-01");
  // 01:30 occurs twice; Luxon resolves it to the later EST occurrence.
  assert.equal(repeated[0].scheduledAt.toISOString(), "2026-11-01T06:30:00.000Z");
});

test("dose document ids use the UTC timestamp to the minute", () => {
  const scheduledAt = new Date("2026-01-10T23:30:00Z");
  assert.equal(
    doseDocumentId("med-a", "sched-1", scheduledAt),
    "med-a_sched-1_202601102330",
  );

  const occurrences = occurrencesForSchedule({
    schedule: dailySchedule({ localTime: "00:30" }),
    timeZone: "Africa/Casablanca",
    now: new Date("2026-01-10T10:00:00Z"),
    days: 1,
  });
  assert.equal(occurrences.length, 1);
  assert.equal(occurrences[0].localDate, "2026-01-10");
  assert.equal(
    doseDocumentId("med-a", "sched-1", occurrences[0].scheduledAt),
    "med-a_sched-1_202601092330",
  );
});

test("invalid schedules produce no occurrences", () => {
  const now = new Date("2026-01-10T10:00:00Z");
  assert.deepEqual(
    occurrencesForSchedule({
      schedule: dailySchedule({ localTime: "8:00" }),
      timeZone: "Africa/Casablanca",
      now,
    }),
    [],
  );
  assert.deepEqual(
    occurrencesForSchedule({
      schedule: dailySchedule({
        recurrenceType: "weekdays",
        weekdays: [0, 8],
      }),
      timeZone: "Africa/Casablanca",
      now,
    }),
    [],
  );
  assert.deepEqual(
    occurrencesForSchedule({
      schedule: dailySchedule(),
      timeZone: "Not/AZone",
      now,
    }),
    [],
  );
});
