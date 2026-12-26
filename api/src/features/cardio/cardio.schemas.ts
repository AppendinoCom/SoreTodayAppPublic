import { z } from 'zod';
import { MODALITY_IDS, NUMBER_METRICS } from '../../engine/cardio/modality.js';
import { RUN_FOCUSES, TRAINING_GOALS } from '../../engine/cardio/prefs.js';
import { NEW_BLOCKS, SESSION_TYPES, TEMPLATES } from '../../engine/cardio/template.js';
import { SEGMENT_KINDS } from '../../engine/cardio/segment.js';
import { cardioTargetDocument } from '../../model/documents.js';
import { calendarDay } from '../../model/primitives.js';

/** What the cardio endpoints take and give (docs/DOMAIN_MODEL.md, the cardio session). */

export const modality = z.enum(MODALITY_IDS).describe('A way to do cardio, by its catalogue id');
const template = z.enum(TEMPLATES);
const sessionType = z.enum(SESSION_TYPES);
const range = z.object({ min: z.number(), max: z.number(), step: z.number() });

export const catalogue = z
  .object({
    activities: z.array(
      z.object({
        id: modality,
        name: z.string(),
        exercise_id: z.string().describe('The exercise a session of it is stored under'),
        planned_as: z
          .object({ type: z.string(), modality: modality.optional() })
          .describe('The activity it is planned as in the weekly plan (`document.activity`)'),
        pace_style: z.enum(['perDistance', 'per500m', 'per100m', 'speed', 'none']),
        has_distance: z.boolean(),
        has_stroke: z.boolean(),
        metrics: z
          .array(z.enum(NUMBER_METRICS))
          .describe('The number fields a finished session is logged with, in order'),
        equipment: z.array(z.string()).describe('Catalogue items it is done on; empty needs none'),
        after_lifting: z.boolean().describe('Whether it can be a short block after lifting'),
      }),
    ),
    templates: z.array(
      z.object({
        id: template,
        minutes: z
          .number()
          .int()
          .nullable()
          .describe('Its usual length, any other fits too; null when it has one of its own'),
      }),
    ),
    builder: z
      .object({
        zones: z
          .array(
            z.object({
              from: z.number().int(),
              to: z.number().int(),
              effort: z.number().int().describe('What a target of it stores next to `zoneTo`'),
            }),
          )
          .describe('The heart-rate zones a part can aim at, one or two next to each other'),
        long_seconds: z.array(z.number().int()).describe('Usual lengths of a single part'),
        short_seconds: z.array(z.number().int()).describe('Usual lengths of work and rest'),
        seconds: range.omit({ step: true }),
        distance: range.omit({ step: true }).describe("In the lifter's unit, km or miles"),
        rounds: range.omit({ step: true }),
      })
      .describe('What a block of a session can be set to'),
    settings: z.object({ weekly: range, after_lifting: range, standalone: range }),
  })
  .meta({ id: 'CardioCatalogue' });

const part = z
  .object({
    seconds: z.number().int().min(1).max(86_400).optional(),
    meters: z.number().gt(0).max(1_000_000).optional(),
    cardio: cardioTargetDocument,
  })
  .meta({ id: 'CardioPart' });

const stepBlock = z.object({ type: z.literal('step'), part });
const intervalBlock = z.object({
  type: z.literal('intervals'),
  work: part,
  rest: part,
  rounds: z.number().int().min(1).max(50),
  rest_after_last: z.boolean(),
});
const block = z.discriminatedUnion('type', [stepBlock, intervalBlock]);

export type BlockInput = z.output<typeof block>;

/** An activity as the weekly plan stores it, as far as the session it starts as goes. */
const plannedActivity = z.looseObject({
  type: z.string(),
  modality: z.string().optional(),
  distanceKm: z.number().min(0).max(10_000).nullable().optional(),
  effort: z.string().optional(),
});

export const sessionRequest = z
  .object({
    template: template
      .optional()
      .describe('Fills in blocks; next to `blocks`, what they came from'),
    minutes: z.number().int().min(1).max(1440).optional().describe('Length for a template or plan'),
    blocks: z.array(block).max(100).optional().describe('A session as it was built'),
    slot: z.looseObject({}).optional().describe('A slot whose stored sets are read as blocks'),
    activity: plannedActivity
      .optional()
      .describe('A planned activity: the session the phone starts it as'),
    add: z.enum(NEW_BLOCKS).optional().describe('Adds a new block of this kind in its place'),
    move: z.object({ from: z.number().int().min(0), to: z.number().int().min(0) }).optional(),
  })
  .meta({ id: 'CardioSessionRequest' });

export type SessionRequest = z.output<typeof sessionRequest>;

const storedSet = part.extend({
  x: z.number().int().optional().describe('How many of it follow each other'),
});

const withSeconds = { total_seconds: z.number().int() };

export const sessionView = z
  .object({
    template: template.describe('What the session came from; `custom` for one of its own'),
    type: sessionType,
    modality: modality.nullable().describe('Only for a planned activity'),
    blocks: z.array(
      z.discriminatedUnion('type', [
        stepBlock.extend(withSeconds),
        intervalBlock.extend(withSeconds),
      ]),
    ),
    parts: z
      .array(
        z.object({
          block: z.number().int().describe('The place of its block, from 0'),
          kind: z.enum(SEGMENT_KINDS),
          seconds: z.number().int(),
          zone_from: z.number().int(),
          zone_to: z.number().int(),
        }),
      )
      .describe('Every part in the order it is done, for drawing the shape of the session'),
    sets: z
      .object({
        warmups: z.array(storedSet).optional(),
        sets: z.array(storedSet).optional(),
      })
      .describe('What a slot stores of it: put in place of its `warmups` and `sets`'),
    segments: z
      .array(part)
      .describe('The same parts one by one: what a planned session keeps as `cardio.segments`'),
    seconds: z.number().int(),
    meters: z.number().nullable().describe('Only when every part is set by distance'),
    can_run: z.boolean().describe('Has a block, and every part a time or a distance'),
  })
  .meta({ id: 'CardioSession' });

export type SessionView = z.output<typeof sessionView>;

const shape = z.object({
  on: z.boolean(),
  minutes: z.number().int().min(1).max(600),
  activity: modality.nullable().describe('null is any'),
});
const focus = z.enum(RUN_FOCUSES);
const zoneBounds = z
  .array(z.number().int().min(30).max(250))
  .length(4)
  .refine((bounds) => bounds.every((bound, i) => i === 0 || bound > (bounds[i - 1] as number)), {
    message: 'The four numbers must rise',
  });
const maxHeartRate = z.number().int().min(100).max(250);
const birthYear = z.number().int().min(1900).max(2100);

export const settingsView = z
  .object({
    goal: z.enum(TRAINING_GOALS).describe("The training profile's; it decides the defaults"),
    focus,
    weekly_minutes: z.number().int().describe('0 is no cardio planned'),
    after_lifting: shape,
    standalone: shape,
    skipped: z.array(modality).describe('Activities the lifter does not do'),
    plans_cardio: z.boolean().describe('Whether cardio is planned at all'),
    heart_zones: zoneBounds
      .nullable()
      .describe("The lifter's own zones: the lowest bpm of zones 2 to 5; null is automatic"),
    max_heart_rate: maxHeartRate.nullable(),
    birth_year: birthYear.nullable(),
    is_default: z.boolean().describe('The cardio settings were never changed'),
  })
  .meta({ id: 'CardioSettings' });

export const settingsChange = z
  .object({
    focus: focus.optional(),
    weekly_minutes: z.number().int().min(0).max(600).optional(),
    after_lifting: shape.partial().optional(),
    standalone: shape.partial().optional(),
    skipped: z.array(modality).optional(),
    heart_zones: zoneBounds.nullable().optional(),
    max_heart_rate: maxHeartRate.nullable().optional(),
    birth_year: birthYear.nullable().optional(),
  })
  .strict()
  .meta({ id: 'CardioSettingsChange' });

export type SettingsView = z.output<typeof settingsView>;
export type SettingsChange = z.output<typeof settingsChange>;

const zoneSeconds = z.array(z.number().int()).length(5).describe('Seconds in zones 1 to 5');

export const weekView = z
  .object({
    week_start: calendarDay,
    target_minutes: z
      .number()
      .int()
      .nullable()
      .describe('A quarter less in a deload week; null when no cardio is planned'),
    is_deload: z.boolean(),
    done_minutes: z.number().int(),
    done_meters: z.number().describe('0 without a distance'),
    planned_minutes: z.number().int().describe('Still planned from the day on, not done yet'),
    left_minutes: z.number().int().describe('Of the target, neither done nor planned'),
    after_lifting_minutes: z.number().int().describe('The share the blocks after lifting take'),
    easy_sessions: z.number().int(),
    hard_sessions: z.number().int(),
    easy_done: z.number().int(),
    hard_done: z.number().int(),
    is_easy_start: z.boolean().describe('A first week, or the first after a break: easy only'),
    weeks_in_a_row: z.number().int().describe('Weeks with cardio right before this one, up to 12'),
    zone_seconds: zoneSeconds,
    suggestion: z
      .object({
        activity: modality.nullable(),
        minutes: z.number().int(),
        effort: z.enum(['easy', 'hard']),
      })
      .nullable()
      .describe('The next session that fills what is left; null when nothing is'),
  })
  .meta({ id: 'CardioWeek' });

export type WeekView = z.output<typeof weekView>;
