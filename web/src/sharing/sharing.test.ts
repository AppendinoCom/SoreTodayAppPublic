import { describe, expect, it } from 'vitest';
import type { PublicShare } from '../api/types';
import { appLinkOf } from './appLink';
import { describeShare, planPreviewOf } from './planPreview';
import { qrPath } from './qr';

const share = {
  plan: {
    format: 'soretoday.plan',
    kind: 'program',
    version: 1,
    exportedAt: '2026-12-21T10:00:00.000Z',
    exercises: [],
    programs: [
      {
        program: {
          id: 'p',
          name: 'Upper Lower',
          days: [
            {
              id: 'u',
              name: 'Upper',
              slots: [{ id: 's1', exercise: 'lib.1', sets: [{ x: 3, reps: '8-10', rir: 2 }] }],
            },
          ],
          weeks: [{ label: 'Week 1' }, {}],
        },
      },
    ],
  },
  exercises: {
    'lib.1': {
      name: 'Bench Press',
      primary_muscles: ['Chest'],
      secondary_muscles: [],
      equipment: [],
    },
  },
} as unknown as PublicShare;

describe('shared plan pages', () => {
  it('shows days with each exercise, its sets and muscles, and the weeks', () => {
    expect(planPreviewOf(share)).toEqual({
      days: [
        {
          id: 'u',
          name: 'Upper',
          rows: [{ id: 's1', name: 'Bench Press', sets: '3 × 8-10 · RIR 2', muscles: 'Chest' }],
        },
      ],
      weeks: ['Week 1', 'Week 2'],
    });
  });

  it('shows a load as a share of a maximum, by the name of its exercise', () => {
    const sets = [{ x: 3, reps: '5', percent: '75-80' }];
    const slots = [
      { id: 'a', exercise: 'lib.1', sets },
      { id: 'b', exercise: 'lib.2', percentOf: 'lib.1', sets },
    ];
    const plan = {
      ...share.plan,
      programs: [{ program: { id: 'p', days: [{ id: 'u', slots }] } }],
    };
    const { rows } = planPreviewOf({ ...share, plan } as unknown as PublicShare).days[0]!;
    expect(rows.map((row) => row.sets)).toEqual([
      '3 × 5 · 75–80% 1RM',
      '3 × 5 · 75–80% of Bench Press',
    ]);
  });

  it('says what a share holds in one line', () => {
    expect(describeShare({ kind: 'program', summary: { days: 4, weeks: 1, exercises: 1 } })).toBe(
      'Program · 4 days · 1 week · 1 exercise',
    );
    const days_per_week = { fewest: 3, most: 6 };
    expect(
      describeShare({
        kind: 'program',
        summary: { days: 18, days_per_week, weeks: 11, exercises: 68 },
      }),
    ).toBe('Program · 3–6 days a week · 11 weeks · 68 exercises');
    expect(describeShare({ kind: 'routines', summary: { days: 1, weeks: 0, exercises: 9 } })).toBe(
      'Routines · 1 routine · 9 exercises',
    );
  });

  it('opens a page in the app through its scheme, the page link kept whole', () => {
    expect(appLinkOf('http://localhost:5173/p/abc')).toBe(
      'com.techcloud.soretoday://plan?link=http%3A%2F%2Flocalhost%3A5173%2Fp%2Fabc',
    );
  });

  it('draws a QR code with a quiet zone', () => {
    const { size, path } = qrPath('https://my.example.com.au/p/abcdefghjk');
    // 21 modules for version 1, 4 more per version, and 4 quiet modules on each side.
    expect((size - 8 - 21) % 4).toBe(0);
    expect(path.startsWith('M4 4h1v1h-1z')).toBe(true);
  });
});
