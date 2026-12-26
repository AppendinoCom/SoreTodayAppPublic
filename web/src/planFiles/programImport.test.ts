import { describe, expect, it } from 'vitest';
import { parseProgramFile } from './programImport';

describe('program import', () => {
  it('reads an exported program and gives it a fresh id', () => {
    const program = parseProgramFile(
      JSON.stringify({
        id: 'old',
        name: 'PPL',
        days: [{ id: 'd1', name: 'Push', slots: [{ id: 's1', exercise: 'lib.0002' }] }],
        weeks: [{ label: 'Week 1' }],
      }),
      'new-id',
    );
    expect(program.id).toBe('new-id');
    expect(program.name).toBe('PPL');
    expect(program.days[0]?.slots?.[0]?.exercise).toBe('lib.0002');
  });

  it('accepts a program resource wrapper and fills missing day ids', () => {
    const program = parseProgramFile(
      JSON.stringify({ document: { name: 'Upper', days: [{ name: 'Upper A' }] } }),
      'p2',
    );
    expect(program.id).toBe('p2');
    expect(program.days[0]?.id).toBe('day-1');
  });

  it('explains what is wrong with a file that is not a program', () => {
    expect(() => parseProgramFile('not json', 'p')).toThrow('not valid JSON');
    expect(() => parseProgramFile('{"days": []}', 'p')).toThrow('needs a name');
    expect(() => parseProgramFile('{"name": "X"}', 'p')).toThrow('days');
    expect(() =>
      parseProgramFile('{"name":"X","days":[{"id":"d","name":"D","slots":"nope"}]}', 'p'),
    ).toThrow('slots must be a list');
  });
});
