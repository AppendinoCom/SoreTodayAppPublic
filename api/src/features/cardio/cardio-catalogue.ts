import type { z } from 'zod';
import { MAX_ROUNDS, MIN_ROUNDS } from '../../engine/cardio/block.js';
import { isOuting, MODALITIES } from '../../engine/cardio/modality.js';
import { plannedAs } from '../../engine/cardio/planned.js';
import { AFTER_LIFTING_RANGE, STANDALONE_RANGE, WEEKLY_RANGE } from '../../engine/cardio/prefs.js';
import { effortOfZone } from '../../engine/cardio/segment.js';
import { templateMinutes, TEMPLATES } from '../../engine/cardio/template.js';
import type { catalogue } from './cardio.schemas.js';

const ZONE_PICKS = [
  [1, 1],
  [1, 2],
  [2, 2],
  [2, 3],
  [3, 3],
  [3, 4],
  [4, 4],
  [4, 5],
  [5, 5],
] as const;

/** What a session can be built of and done on; the same for everyone. */
export const CATALOGUE: z.output<typeof catalogue> = {
  activities: MODALITIES.map((m) => ({
    id: m.id,
    name: m.name,
    exercise_id: m.exerciseId,
    planned_as: plannedAs(m.id),
    pace_style: m.paceStyle,
    has_distance: m.hasDistance,
    has_stroke: m.hasStroke,
    metrics: [...m.metrics],
    equipment: [...m.equipment],
    after_lifting: !isOuting(m.id),
  })),
  templates: TEMPLATES.map((id) => ({ id, minutes: templateMinutes(id) })),
  builder: {
    zones: ZONE_PICKS.map(([from, to]) => ({ from, to, effort: effortOfZone(from) })),
    long_seconds: [300, 600, 900, 1200, 1800, 2700, 3600, 5400],
    short_seconds: [10, 15, 20, 30, 40, 45, 60, 90, 120, 180, 240, 300],
    seconds: { min: 5, max: 14_400 },
    distance: { min: 0.1, max: 100 },
    rounds: { min: MIN_ROUNDS, max: MAX_ROUNDS },
  },
  settings: {
    weekly: { ...WEEKLY_RANGE },
    after_lifting: { ...AFTER_LIFTING_RANGE },
    standalone: { ...STANDALONE_RANGE },
  },
};
