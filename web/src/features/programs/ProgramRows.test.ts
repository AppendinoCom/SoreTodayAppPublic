import { describe, expect, it } from 'vitest';
import type { ProgramSummary } from '../../api/types';
import { menuItemsOf } from './ProgramRows';

const program = (isActive: boolean | null): ProgramSummary => ({
  id: 'p',
  name: 'P',
  updated_at: '2026-12-21T09:00:00.000000Z',
  run:
    isActive === null
      ? null
      : {
          ...{ id: 'p', updated_at: '2026-12-21T09:00:00.000000Z', cycle: 1 },
          ...{ is_active: isActive, started_at: '2026-11-09T08:00:00.000000Z', paused_at: null },
          ...{ next_week_number: null, next_day_id: null, next_set_at: null, skipped_days: [] },
        },
});

const labels = (isActive: boolean | null, readOnly = false) =>
  menuItemsOf(program(isActive), {
    readOnly,
    onUse: () => undefined,
    onDuplicate: () => undefined,
    onDelete: () => undefined,
    onShare: () => undefined,
  }).map((item) => item.label);

describe('the menu of a program', () => {
  it('deletes only a program that is not followed, as the app does', () => {
    expect(labels(null)).toEqual(['Use this program', 'Duplicate', 'Share', 'Delete']);
    expect(labels(false)).toEqual(['Use this program', 'Duplicate', 'Share', 'Delete']);
    expect(labels(true)).toEqual(['Duplicate', 'Share']);
  });

  it('only follows and shares where a coach keeps the plan', () => {
    expect(labels(false, true)).toEqual(['Use this program', 'Share']);
  });
});
