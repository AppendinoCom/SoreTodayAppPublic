import { z } from 'zod';
import {
  CHECK_KINDS,
  CHECK_STATUSES,
  type CheckKind,
  type CheckStatus,
} from '../../engine/plan-check/finding.js';
import {
  BALANCE_SIDES,
  MOVEMENT_PATTERNS,
  type MovementPattern,
} from '../../engine/plan-check/patterns.js';
import { weekKinds } from '../../engine/plan/week-kind.js';
import { EXPERIENCE_LEVELS, TRAINING_GOALS } from '../../engine/stats/muscle-load.js';
import { programDocument, routineDocument } from '../../model/documents.js';

/** The names of the app's checks as the API spells them. */
const snake = (name: string) => name.replace(/[A-Z]/g, (letter) => `_${letter.toLowerCase()}`);
export type Snake<S extends string> = S extends `${infer A}${infer Rest}`
  ? `${A extends Lowercase<A> ? A : `_${Lowercase<A>}`}${Snake<Rest>}`
  : S;
const snakes = <const T extends readonly string[]>(names: T) =>
  names.map(snake) as { [K in keyof T]: Snake<T[K]> };

export const checkId = (kind: CheckKind) => snake(kind) as Snake<CheckKind>;
export const statusId = (status: CheckStatus) => snake(status) as Snake<CheckStatus>;
export const patternId = (pattern: MovementPattern) => snake(pattern) as Snake<MovementPattern>;

const status = z
  .enum(snakes(CHECK_STATUSES))
  .describe('`on_target`, `worth_a_look`, or `holding_back`: likely to cost results until changed');
const check = z.enum(snakes(CHECK_KINDS));
const sets = z.number().describe('Per seven days in a week, as they are in a session');

const cause = z.object({
  day_id: z.string(),
  slot_id: z.string(),
  exercise_id: z.string().describe('Its name is in `exercise_names`'),
  sets: z.number().describe('What it gives; a helper muscle takes part of a set'),
});

const finding = z
  .object({
    check,
    name: z.string().describe('The name of the check'),
    status,
    is_guideline: z
      .boolean()
      .describe('Research sets no firm standard for it; it never holds a plan back'),
    title: z.string().describe('What was found'),
    text: z.string().describe('Why it matters'),
    fix: z.string().nullable().describe('What would help'),
    weeks: z
      .string()
      .nullable()
      .describe('`In weeks 1–3, 5`; null for the plan as a whole and without several weeks'),
    week: z
      .number()
      .int()
      .nullable()
      .describe('The program week to look at: the worst one, or the one the finding is about'),
    muscle: z.string().nullable(),
    day_id: z.string().nullable().describe('A program day, or a weekday (`1` to `7`) of a week'),
    other_day_id: z.string().nullable().describe('The second of two days in a row'),
    causes: z.array(cause).describe('What feeds the number, most first'),
  })
  .meta({ id: 'PlanFinding' });

const muscle = z.object({
  muscle: z.string(),
  sets,
  min: z.number().nullable().describe('The range for the goal; null for a muscle not graded'),
  max: z.number().nullable(),
  status: status.nullable(),
  causes: z.array(cause),
});

const day = z.object({
  day_id: z.string(),
  routine_id: z.string().nullable().describe('The routine trained; null in a program'),
  name: z.string(),
  position: z.number().int().describe('Its calendar day within the week, from 0'),
  sets: z.number(),
  minutes: z.number().int(),
  minutes_status: status.nullable().describe('Against the time for a session; null when not known'),
  muscles: z.array(
    z.object({
      muscle: z.string(),
      sets: z.number(),
      in_a_row: status
        .nullable()
        .describe('Set when the muscle is trained hard on this day and one next to it'),
    }),
  ),
});

const side = z.object({ side: z.enum(BALANCE_SIDES), sets });

const week = z
  .object({
    week_number: z.number().int().describe('From 1; 1 outside a program'),
    kind: z.enum(weekKinds),
    sets,
    status: status.describe('The worst of the week'),
    muscles: z
      .array(muscle)
      .describe('The graded muscles, big ones first, then the others the week trains'),
    days: z.array(day).describe('The training days in calendar order'),
    balances: z.array(
      z.object({
        check,
        first: side,
        second: side,
        min: z.number().describe('Sets of the second for one of the first, a guideline'),
        max: z.number(),
        status,
      }),
    ),
    movements: z.array(
      z.object({ movement: z.enum(snakes(MOVEMENT_PATTERNS)), name: z.string(), sets }),
    ),
    reps: z
      .object({ heavy: z.number(), moderate: z.number(), light: z.number() })
      .describe('Working sets of 1–5, 6–12 and 13 or more reps'),
    not_classified: z
      .array(z.object({ exercise_id: z.string(), name: z.string() }))
      .describe('Exercises that count for muscles but not for movements and balances'),
  })
  .meta({ id: 'PlanCheckWeek' });

export const planCheckSchema = z
  .object({
    subject: z.object({
      kind: z.enum(['program', 'week', 'routine']),
      id: z.string().nullable().describe('Null for the week of routines'),
      name: z.string().nullable(),
    }),
    checked_for: z.object({
      goal: z.enum(TRAINING_GOALS),
      level: z.enum(EXPERIENCE_LEVELS),
      session_minutes: z
        .number()
        .int()
        .nullable()
        .describe('Null until the lifter saves a training profile'),
    }),
    is_empty: z.boolean().describe('No exercise in it yet, so nothing is checked'),
    counts: z.object({
      on_target: z.number().int().describe('Checks, each listed in `on_target`'),
      worth_a_look: z.number().int().describe('Findings, each listed in `findings`'),
      holding_back: z.number().int().describe('Findings, each listed in `findings`'),
    }),
    findings: z.array(finding).describe('What to look at, worst first'),
    on_target: z.array(z.object({ check, name: z.string() })),
    shown_week: z.number().int().describe('The week to show first: the first normal one'),
    weeks: z.array(week).describe('Empty when `detail` is `summary`'),
    exercise_names: z.record(z.string(), z.string()),
  })
  .meta({ id: 'PlanCheck' });
export type PlanCheckView = z.output<typeof planCheckSchema>;

export const planCheckQuery = z.object({
  detail: z
    .enum(['full', 'summary'])
    .default('full')
    .describe('`summary` leaves the numbers of each week out'),
});

export const planCheckBody = z
  .union([z.object({ program: programDocument }), z.object({ routine: routineDocument })])
  .meta({ id: 'PlanCheckRequest' });
export type PlanCheckRequest = z.output<typeof planCheckBody>;
