import { z } from 'zod';
import { calendarDay } from './primitives.js';

/**
 * What the numbers of a day are made of, as the lifter's phone worked them out (algorithm 3 and
 * later). The server neither computes nor checks a number: it names the fields so that the web and
 * MCP can read them, takes every other key as it comes and refuses nothing for an unknown word, so
 * a newer app is never held up. Words are the app's own names.
 */

const word = z.string().max(40);
const number = z.number();
const count = z.number().int().min(0);
/** Minutes after midnight on the wall clock of the phone. */
const clockMinute = z.number().int().min(-1440).max(2880);
const moment = z.iso.datetime({ offset: true });
const range = { low: number.nullish(), high: number.nullish() };

const readinessPart = z.looseObject({
  part: word.describe('hrv, nightHr, sleep or body'),
  points: number.describe('0-100'),
  weight: number.describe('Share of the score, %'),
  value: number.nullish(),
  from: word.nullish().describe('watch or typed'),
  kind: word.nullish().describe('How it was measured, e.g. sdnn or rmssd'),
  ...range,
});

const readinessWarning = z.looseObject({
  signal: word.describe('breathing, temperature or spo2'),
  value: number,
  fromMean: number.describe("Against the lifter's own mean"),
  points: number.describe('Points taken off; 0 within the normal range'),
  ...range,
});

const readinessDetails = z
  .looseObject({
    source: word.describe('watch, checkIn or both'),
    confidence: word.describe('checkInOnly, learning or full'),
    learning: z.boolean().nullish(),
    parts: z.array(readinessPart),
    weighted: number.describe('The parts together, before anything is taken off'),
    warnings: z.array(readinessWarning),
    warningPoints: number,
    loadPenalty: number.nullish().describe("Off for yesterday's Strain, without heart data"),
    yesterdayStrain: number.nullish(),
    level: word.describe('What it suggests for the plan: asPlanned, hold or lighter'),
    restFirst: z.boolean().nullish().describe('A rest day is suggested before a lighter session'),
    line: word.describe('The line of advice, by its name in the app'),
    lineFor: z.string().max(500).nullish().describe('The session the line names'),
  })
  .meta({ id: 'WellnessReadinessDetails' });

const sleepNeededParts = z.looseObject({
  needed: count,
  goal: count,
  training: number.describe("More for the day's training, minutes"),
  trainingPoints: number,
  payback: number.describe('More to pay back the debt, minutes'),
  debt: number,
});

const sleepDetails = z
  .looseObject({
    logged: z.boolean().nullish().describe('The night comes from the check-in'),
    asleep: count.nullish(),
    needed: number.nullish().describe('Minutes of sleep the night needed, not rounded'),
    band: word.nullish().describe('great, good, fair or poor'),
    bedtime: clockMinute.nullish(),
    wake: clockMinute.nullish(),
    usualBedtime: clockMinute.nullish(),
    parts: z
      .array(z.looseObject({ part: word, points: number, weight: number }))
      .nullish()
      .describe('Points 0-100 and share of the score, %'),
    missing: z.array(z.looseObject({ part: word, why: word })).nullish(),
    deepTarget: number.nullish(),
    remTarget: number.nullish(),
    bank: z.number().int().describe('Minutes over (or, below zero, under) the goal in 7 nights'),
    bankNights: z
      .array(
        z.looseObject({
          minutes: number.nullish().describe('Against the goal; absent without data'),
          weight: number.describe('How much the night counts in the bank, 0-1'),
        }),
      )
      .nullish()
      .describe('The nights the bank is made of, newest first; absent from an older app'),
    tonight: sleepNeededParts,
  })
  .meta({ id: 'WellnessSleepDetails' });

const session = z.looseObject({
  workout: z.string().max(200).describe('Id of the workout'),
  hardSets: count.nullish(),
  easySets: count.nullish(),
  lifting: number.nullish().describe('Load points'),
  cardio: z
    .array(
      z.looseObject({
        exercise: z.string().max(200),
        points: number,
        minutes: number,
        weight: number.nullish().describe('Points a minute, without minutes in each zone'),
        zones: z.array(number).max(10).nullish().describe('Minutes in each heart-rate zone'),
      }),
    )
    .nullish(),
});

const strain = z
  .looseObject({
    value: count.describe('Strain, 0-100'),
    lifting: number.describe('Load points'),
    cardio: number.describe('Load points'),
    usualDay: number.nullish().describe('Load points of a usual training day'),
    usualDayReads: number.nullish().describe('The Strain such a day reads as'),
    target: z.looseObject(range).nullish().describe("The range the day's Readiness sets"),
    planned: number.nullish().describe('Strain once the plan of the day is done'),
    sessions: z.array(session).nullish(),
  })
  .meta({ id: 'WellnessStrain' });

const loadParts = { lifting: number, cardio: number };

const trainingLoad = z
  .looseObject({
    status: word.describe('calibrating, below, steady, building, pushing or overreaching'),
    ...loadParts,
    usual: number.nullish().describe('Load points of a usual week'),
    ratio: number.nullish(),
    notRecovering: z.boolean().nullish(),
    weeks: z.array(z.looseObject(loadParts)).describe('Six blocks of 7 days, oldest first'),
  })
  .meta({ id: 'WellnessLoad' });

const energy = z
  .looseObject({
    wokeAt: moment,
    strain: number,
    trainingPoints: number,
    stress: count.nullish(),
    stressPoints: number,
    course: z
      .array(z.looseObject({ after: count, value: z.number().int() }))
      .describe('The estimate from each minute after waking on, as long as nothing is trained'),
    tonight: z.number().int().nullish(),
    tonightStrain: number.nullish(),
    bedtime: moment.nullish(),
  })
  .meta({ id: 'WellnessEnergy' });

const marker = z
  .looseObject({
    value: number,
    day: calendarDay.nullish().describe('The day it is from, when that is an earlier one'),
    kind: word.nullish(),
    from: word.nullish().describe('typed or logged; absent when measured'),
    average: number.nullish().describe('Mean of the last 7 days'),
    ...range,
    mark: word.nullish().describe('Where the value lies against the normal range'),
    nights: count.nullish().describe('Days known so far, while the normal range is learned'),
    needed: number.nullish().describe('Sleep needed that night, minutes'),
  })
  .meta({ id: 'WellnessMarker' });

const age = z
  .looseObject({
    missing: word.nullish(),
    age: z.number().int().nullish(),
    estimate: number.nullish(),
    years: number.nullish(),
    nights: count,
    heartDays: count,
    checkIns: count,
    factors: z.array(
      z.looseObject({ factor: word, years: number, input: number, expected: number.nullish() }),
    ),
    leftOut: z.array(word).nullish(),
  })
  .meta({ id: 'WellnessAge' });

const heartZones = z
  .looseObject({
    lowers: z.array(number).describe('The lowest bpm of zones 2 to 5'),
    from: word.describe('reserve (resting and maximum heart rate) or maximum (that alone)'),
  })
  .meta({ id: 'WellnessHeartZones' });

const normalRanges = {
  readiness: z.looseObject(range).nullish(),
  sleep: z.looseObject(range).nullish(),
};

/** The parts of a snapshot that say what its numbers are made of, by their key. */
export const snapshotDetails = {
  readinessDetails: readinessDetails.nullish(),
  sleepDetails: sleepDetails.nullish(),
  strain: strain.nullish(),
  load: trainingLoad.nullish(),
  energy: energy.nullish().describe('Only of the day the phone last wrote as today'),
  markers: z.record(word, marker).nullish().describe('The biomarkers of the day, by name'),
  normals: z
    .looseObject({
      ...normalRanges,
      after: z.looseObject(normalRanges).nullish().describe('The same with the day counted'),
    })
    .nullish()
    .describe("The scores' usual range as it stood that day"),
  age: age.nullish().describe('Biological age: an estimate from habits, not a measurement'),
  heartZones: heartZones
    .nullish()
    .describe(
      "The automatic heart-rate zones, whatever the lifter's own are; only of the day the phone last wrote as today",
    ),
};

export type SnapshotDetail = keyof typeof snapshotDetails;

export const SNAPSHOT_DETAILS = Object.keys(snapshotDetails) as SnapshotDetail[];
