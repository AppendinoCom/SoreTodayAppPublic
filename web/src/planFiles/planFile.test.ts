import { describe, expect, it } from 'vitest';
import legacyCases from '../../../fixtures/legacy-program.json';
import { contentsOf, importOfFile, planFileName, planOfFile } from './planFile';

describe('plan files on the web', () => {
  const at = new Date('2026-12-21T10:00:00Z');

  it('takes a plan file as it is and wraps an older program JSON of the editor', () => {
    const plan = { format: 'soretoday.plan', kind: 'routines', version: 1 };
    expect(planOfFile(JSON.stringify(plan), 'new', at)).toEqual(plan);
    const old = planOfFile(JSON.stringify({ name: 'PPL', days: [{ name: 'Push' }] }), 'new', at);
    expect(old).toMatchObject({ format: 'soretoday.plan', kind: 'program', name: 'PPL' });
    expect(old.programs?.[0]).toMatchObject({ program: { id: 'new', days: [{ id: 'day-1' }] } });
  });

  it('sends a v2 program as it is for the server to convert', () => {
    for (const { legacy } of legacyCases.cases)
      expect(importOfFile(JSON.stringify(legacy), 'new', at)).toEqual({ legacy });
    const plan = { format: 'soretoday.plan', kind: 'routines', version: 1 };
    expect(importOfFile(JSON.stringify(plan), 'new', at)).toEqual({ plan });
    expect(() => importOfFile('nope', 'new', at)).toThrow(/JSON/);
  });

  it('refuses a backup and what is not JSON', () => {
    expect(() => planOfFile('{"format":"soretoday.backup"}', 'n', at)).toThrow(/backup/);
    expect(() => planOfFile('nope', 'n', at)).toThrow(/JSON/);
  });

  it('names the file as the app does', () => {
    expect(planFileName('Upper / Lower 2x', 'program', at)).toBe(
      'plan-upper-lower-2x-2026-12-21.json',
    );
    expect(planFileName('', 'routines', at)).toBe('plan-routines-2026-12-21.json');
  });
});

describe('what a file brings', () => {
  it('is named and counted, the exercises it carries too', () => {
    const plan = {
      ...{ format: 'soretoday.plan', version: 1, kind: 'routines', exportedAt: '2026-12-23' },
      ...{ name: ' Push day ', routines: [{}, {}], exercises: [{}] },
    };
    expect(contentsOf({ plan } as unknown as Parameters<typeof contentsOf>[0])).toEqual({
      name: 'Push day',
      counts: '2 routines, 1 exercise of its own',
    });
    expect(contentsOf({ legacy: { program_name: 'Old', weeks: {} } })).toEqual({
      name: 'Old',
      counts: '1 program',
    });
  });
});
