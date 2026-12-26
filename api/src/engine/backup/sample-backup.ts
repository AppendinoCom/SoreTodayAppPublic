import type { AppBackup } from './backup-format.js';

/**
 * A small backup made by hand in the shape `backup_codec.dart` writes: one of everything, with the
 * optional fields both present and absent. Made-up content only.
 */
export const SAMPLE_BACKUP: AppBackup = {
  format: 'soretoday.backup',
  version: 3,
  exportedAt: '2026-12-05T18:00:00.000Z',
  settings: {
    weightUnit: 'kg',
    timerEnabled: true,
    plates: { kg: [25, 20, 15, 10, 5, 2.5, 1.25] },
    activeGym: 'gym-home',
  },
  exercises: [
    {
      id: 'lib.bench-press',
      name: 'Bench Press',
      source: 'library',
      libraryId: 'bench-press',
      note: 'Pause on the chest',
    },
    {
      id: 'own.band-pull-apart',
      name: 'Band Pull-Apart',
      muscles: ['Rear Delts'],
      secondaryMuscles: ['Upper Back'],
      equipment: ['band'],
      custom: true,
      steps: ['Hold the band at shoulder height', 'Pull it apart'],
    },
    {
      id: 'plank-hold',
      name: 'Plank',
      muscles: ['Abs'],
      input: 'time',
      video: 'https://example.com/plank',
      subs: ['own.band-pull-apart'],
      archived: true,
    },
  ],
  programs: [
    {
      program: {
        schema: 3,
        id: 'own.two-day',
        name: 'Two Day Split',
        shortDescription: 'Upper and lower',
        days: [
          {
            id: 'd1',
            name: 'Upper',
            slots: [
              {
                id: 'd1.bench',
                exercise: 'lib.bench-press',
                warmups: [{ x: 2, reps: '8', rest: 60 }],
                sets: [{ x: 3, reps: '6-8', rir: 2, rest: 150 }],
              },
            ],
          },
          { id: 'd2', name: 'Rest' },
        ],
        weeks: [
          { label: 'Week 1' },
          { label: 'Week 2', patches: { 'd1.bench': { sets: [{ x: 3, reps: '5', rir: 1 }] } } },
        ],
      },
      // A program the lifter made: no original to go back to.
      original: null,
      run: {
        cycle: 1,
        active: true,
        startedAt: '2026-11-30T07:00:00.000Z',
        next: { week: 1, day: 'd2', setAt: '2026-12-02T07:00:00.000Z' },
      },
      changes: [
        {
          slot: 'd1.bench',
          cycle: 1,
          week: 1,
          day: 'd1',
          patch: { exercise: 'own.band-pull-apart' },
          changedAt: '2026-12-01T07:00:00.000Z',
        },
        { slot: 'd1.bench', cycle: 1, week: 2, day: 'd1', changedAt: '2026-12-03T07:00:00.000Z' },
      ],
    },
    { program: { schema: 3, id: 'own.unused', name: 'Not Started', days: [] } },
    {
      program: {
        schema: 3,
        id: 'shared.full-body',
        name: 'Full Body (edited)',
        days: [{ id: 'fb1', name: 'Day 1', slots: [{ id: 'fb1.a', exercise: 'plank-hold' }] }],
      },
      original: {
        schema: 3,
        id: 'shared.full-body',
        name: 'Full Body',
        days: [{ id: 'fb1', name: 'Day 1', slots: [{ id: 'fb1.a', exercise: 'lib.bench-press' }] }],
      },
    },
  ],
  routines: [
    {
      routine: {
        id: 'routine-b',
        name: 'Quick Pull',
        slots: [{ id: 'rb.1', exercise: 'own.band-pull-apart', sets: [{ x: 2, reps: '15' }] }],
        progression: 'linear',
      },
      createdAt: '2026-11-20T10:00:00.000Z',
      updatedAt: '2026-11-21T10:00:00.000Z',
      folderId: 'folder-pull',
    },
    {
      routine: { id: 'routine-a', name: 'Empty' },
      createdAt: '2026-11-22T10:00:00.000Z',
      updatedAt: '2026-11-22T10:00:00.000Z',
    },
  ],
  routineFolders: [
    { id: 'folder-pull', name: 'Pull days' },
    { id: 'folder-empty', name: 'Someday' },
  ],
  workouts: [
    {
      id: 'w-program',
      startedAt: '2026-12-01T07:05:00.000Z',
      completedAt: '2026-12-01T08:00:00.000Z',
      position: { program: 'own.two-day', cycle: 1, week: 1, day: 'd1' },
      order: ['/plank-hold', 'd1.bench'],
      exercises: [
        {
          exercise: 'lib.bench-press',
          slot: 'd1.bench',
          sets: [
            { type: 'warmup', index: 0, weight: 40, reps: 8, at: '2026-12-01T07:10:00.000Z' },
            {
              type: 'warmup',
              index: 1,
              weight: 60,
              reps: 8,
              rest: 60,
              at: '2026-12-01T07:12:00.000Z',
            },
            { index: 0, weight: 82.5, reps: 8, rir: 2, rest: 150, at: '2026-12-01T07:15:00.000Z' },
            {
              index: 1,
              weight: 82.5,
              reps: 7,
              at: '2026-12-01T07:18:00.123456Z',
              modifiedAt: '2026-12-01T07:30:00.000Z',
            },
          ],
        },
        {
          exercise: 'plank-hold',
          sets: [{ index: 0, seconds: 60, at: '2026-12-01T07:40:00.000Z' }],
          extraSets: { working: 1 },
          removedSets: { warmup: [0] },
        },
      ],
    },
    {
      id: 'w-free',
      startedAt: '2026-12-04T17:00:00.000Z',
      plan: {
        id: 'routine-b',
        name: 'Quick Pull',
        slots: [{ id: 'rb.1', exercise: 'own.band-pull-apart' }],
      },
      routine: 'routine-b',
      name: 'Quick Pull',
      exercises: [
        {
          exercise: 'own.band-pull-apart',
          slot: 'rb.1',
          sets: [{ index: 0, weightText: 'red band', reps: 15, at: '2026-12-04T17:05:00.000Z' }],
          completedAt: '2026-12-04T17:06:00.000Z',
        },
        { exercise: 'lib.bench-press', sets: [], skipped: true },
        {
          exercise: 'own.row-erg',
          sets: [
            {
              index: 0,
              seconds: 300,
              meters: 1250,
              cardio: { level: 6, hr: 152 },
              at: '2026-12-04T17:30:00.000Z',
            },
          ],
        },
      ],
    },
  ],
  notes: [
    {
      exercise: 'lib.bench-press',
      text: 'Elbows in',
      createdAt: '2026-12-01T07:20:00.000Z',
      position: { program: 'own.two-day', cycle: 1, week: 1, day: 'd1' },
    },
    {
      exercise: 'plank-hold',
      text: 'Felt easy',
      createdAt: '2026-12-02T07:20:00.000Z',
      editedAt: '2026-12-02T08:00:00.000Z',
    },
  ],
  progressResets: { 'lib.bench-press': '2026-11-25T00:00:00.000Z' },
  gyms: [
    { id: 'gym-home', name: 'Home', equipment: ['dumbbell', 'bench', 'band'] },
    {
      id: 'gym-city',
      name: 'City Gym',
      equipment: ['barbell', 'flat-bench', 'leg-press', 'dual-cable', 'treadmill', 'cable'],
      note: 'Closes at 22:00',
      weights: {
        dumbbells: [2.5, 5, 7.5, 10, 12.5, 15],
        kettlebells: [8, 12, 16],
        kettlebellCounts: [{ kg: 16, count: 2 }],
        plates: { bar: 20, dumbbell: 2.5, otherBar: 10, plates: [20, 10, 5, 2.5, 1.25] },
        stack: { min: 5, max: 100, step: 5 },
        bands: [
          { color: '#D94141', name: 'Light', minKg: 7, maxKg: 16 },
          { color: '#2B2B2B', minKg: 11, maxKg: 27, count: 2 },
          { color: '#3E9B4F' },
        ],
      },
    },
  ],
  weekPlan: { '1': 'routine-b', '4': 'routine-a' },
  dayMoves: [{ from: '2026-12-01', to: '2026-12-02', movedAt: '2026-12-01T06:00:00.000Z' }],
  weighIns: [
    { id: 'wi-1', day: '2026-12-01', kg: 82.4 },
    { id: 'wi-2', day: '2026-12-04', kg: 82.1 },
  ],
  bodyMeasurements: [
    { id: 'bm-1', day: '2026-12-01', kind: 'body_fat', value: 18.5 },
    { id: 'bm-2', day: '2026-12-01', kind: 'waist', value: 84 },
    { id: 'bm-3', day: '2026-12-04', kind: 'biceps_left', value: 37.5 },
  ],
  plannedSessions: [
    {
      id: 'ps-1',
      day: '2026-12-07',
      kind: 'strength',
      order: 0,
      document: {
        title: 'Day 1',
        minutes: 60,
        reason: 'programNext',
        strength: { source: 'program', programId: 'own.two-day', weekNumber: 1, dayId: 'd1' },
        workoutId: 'w-program',
      },
      createdAt: '2026-12-06T08:00:00.000Z',
      updatedAt: '2026-12-06T08:00:00.000Z',
    },
    {
      id: 'ps-2',
      day: '2026-12-07',
      kind: 'cardio',
      order: 1,
      document: {
        minutes: 30,
        reason: 'zone2Base',
        cardio: { type: 'easy', modality: 'bike', zone: 2 },
      },
      createdAt: '2026-12-06T08:00:00.000Z',
      updatedAt: '2026-12-06T09:30:00.000Z',
    },
    {
      id: 'ps-3',
      day: '2026-12-08',
      kind: 'rest',
      order: 0,
      document: { reason: 'restAfterHard' },
      createdAt: '2026-12-06T08:00:00.000Z',
      updatedAt: '2026-12-06T08:00:00.000Z',
    },
  ],
  // Made-up wellness values, not a real lifter's.
  wellnessDays: [
    {
      day: '2026-12-04',
      sleep: {
        start: '2026-12-03T22:40:00.000Z',
        end: '2026-12-04T06:30:00.000Z',
        asleepFrom: '2026-12-03T22:55:00.000Z',
        asleepTo: '2026-12-04T06:20:00.000Z',
        asleepMinutes: 420,
        inBedMinutes: 470,
        awakeMinutes: 50,
        awakenings: 2,
        hasStages: true,
        deepMinutes: 80,
        remMinutes: 95,
        lightMinutes: 245,
        source: 'Test Watch',
      },
      hrv: 44.5,
      hrvKind: 'sdnn',
      nightHr: 54,
      restingKind: 'night',
    },
    { day: '2026-12-05', steps: 6100 },
  ],
  wellnessCheckIns: [
    {
      day: '2026-12-05',
      soreness: 2,
      rested: 4,
      stress: 2,
      answeredAt: '2026-12-05T07:10:00.000Z',
    },
  ],
};
