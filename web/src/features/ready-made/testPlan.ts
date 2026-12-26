import type { CatalogPlan, CatalogPlanDetail } from '../../api/types';

/** A plan of the catalogue for the tests of this folder. */
export const testPlan = (own: Partial<CatalogPlan> = {}): CatalogPlan => ({
  id: 'strong',
  form: 'program',
  type: 'program',
  name: 'Strong Eight',
  summary: 'Eight weeks of heavy squats.',
  version: '1',
  weeks: 8,
  cycle_days: null,
  days_per_week: { fewest: 3, most: 4 },
  levels: ['intermediate'],
  audience: 'all',
  goals: [],
  split: [],
  equipment: [],
  visibility: 'everyone',
  is_owned: false,
  owned_program_id: null,
  ...own,
});

const exercise = (id: string, name: string, own = {}) => ({
  id,
  name,
  note: null,
  video_url: null,
  substitution_ids: [],
  ...own,
});

/** The same plan with its third week: a day of squats, and a day of rest. */
export const testDetail = (own: Partial<CatalogPlanDetail> = {}): CatalogPlanDetail =>
  ({
    ...testPlan(),
    description: 'For **strength**.\n• Squat often.',
    techniques: [{ id: 'myo', name: 'Myo-reps', description: 'Rest 5 seconds, then go on.' }],
    week_list: [
      { number: 1, label: 'Week 1', note: null, kind: 'intro' },
      { number: 2, label: null, note: null, kind: 'normal' },
      { number: 3, label: 'Heavy', note: 'Leave one rep.', kind: 'deload' },
    ],
    week: {
      number: 3,
      label: 'Heavy',
      note: 'Leave one rep.',
      kind: 'deload',
      days: [
        {
          id: 'd1',
          name: 'Lower',
          note: 'Warm up well.',
          slots: [
            {
              id: 's1',
              exercise: 'squat',
              warmups: [{ x: 2, reps: '5' }],
              sets: [{ x: 3, reps: '5', percent: '75-80', rir: 2 }],
              restNote: '2-3 min',
            },
            {
              id: 's2',
              exercise: 'curl',
              superset: 'g',
              technique: 'myo',
              note: 'Slow.',
              subs: ['row'],
              sets: [{ x: 2, reps: '10-12', rir: 1, rest: 90 }],
            },
            { id: 's3', exercise: 'row', superset: 'g', sets: [{ x: 2, reps: '10' }] },
          ],
        },
        { id: 'd2', name: 'Rest', slots: [] },
      ],
    },
    exercises: [
      exercise('squat', 'Back Squat', {
        note: 'Sit back.',
        video_url: 'https://example.test/squat',
        substitution_ids: ['press'],
      }),
      exercise('press', 'Leg Press', { video_url: 'https://example.test/press' }),
      exercise('curl', 'Cable Curl', { note: 'Not this one.' }),
      exercise('row', 'Cable Row'),
    ],
    ...own,
  }) as CatalogPlanDetail;
