import { describe, expect, it } from 'vitest';
import type { Program } from '../../api/types';
import { newProgram } from '../../editor/program';
import { importedVersionOf } from './importedVersion';

const plan = newProgram('p', { name: 'PPL', days: 2, weeks: 4 });
const row = (original: unknown) => ({ id: 'p', original }) as Pick<Program, 'id' | 'original'>;
const NOTHING = { week: 0, day_ids: [] };

describe('the imported version of a program', () => {
  it('is there only for a plan that came from somewhere and was changed since', () => {
    expect(importedVersionOf(row(null), plan, NOTHING)).toBeNull();
    expect(importedVersionOf(row({ ...plan, id: 'theirs' }), plan, NOTHING)).toBeNull();
    const keyed = { ...plan, weekKeys: ['1', '2', '3', '4'] };
    expect(importedVersionOf(row(plan), keyed, NOTHING)).toBeNull();
    const renamed = { ...plan, name: 'Mine' };
    expect(importedVersionOf(row(plan), renamed, NOTHING)).toEqual({
      document: plan,
      blocked: null,
    });
  });

  it('keeps the days and weeks with a log', () => {
    const shorter = { ...plan, weeks: plan.weeks?.slice(0, 2), days: plan.days.slice(0, 1) };
    const second = plan.days[1]!.id;
    const blocked = (trained: { week: number; day_ids: string[] }) =>
      importedVersionOf(row(shorter), plan, trained)?.blocked;
    expect(blocked({ week: 2, day_ids: [plan.days[0]!.id] })).toBeNull();
    expect(blocked({ week: 1, day_ids: [second] })).toMatch(/lacks a day/);
    expect(blocked({ week: 3, day_ids: [] })).toMatch(/ends before week 3/);
  });
});
