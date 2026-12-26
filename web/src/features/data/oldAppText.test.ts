import { describe, expect, it } from 'vitest';
import { ApiProblem } from '../../api/client';
import { SOURCE_APPS } from './importText';
import { isOldAppExport, oldAppRejection } from './oldAppText';

const refused = (code: string) => new ApiProblem('Title', 400, code, null, null, { code });

describe('an export of the old app', () => {
  it('stands among the apps where the app has it', () => {
    expect(SOURCE_APPS.map(({ format }) => format)).toEqual([
      ...['hevy', 'strong', 'fitnotes', 'fitbod', 'oldApp', 'soretoday'],
    ]);
  });

  it('is told by the program in it', () => {
    expect(isOldAppExport({ program: { program_name: 'P', weeks: {} }, logs: {} })).toBe(true);
    expect(isOldAppExport({ program_name: 'P', weeks: {} })).toBe(false);
    expect(isOldAppExport({ format: 'soretoday.backup', programs: [] })).toBe(false);
    expect(isOldAppExport([])).toBe(false);
  });

  it('says where a file of another kind goes', () => {
    const textOf = (parsed: unknown) =>
      oldAppRejection(parsed, refused('not_an_old_app_export')).text;
    expect(textOf({ program_name: 'P', weeks: {} })).toContain('only a program');
    expect(textOf({ format: 'soretoday.backup' })).toContain('Import backup');
    expect(textOf({ format: 'soretoday.plan' })).toContain('shared plan');
    expect(textOf({})).toContain('not an export');
  });

  it('says why a good one was not taken', () => {
    expect(oldAppRejection(undefined, new SyntaxError()).text).toContain('could not be read');
    expect(oldAppRejection({}, refused('managed_by_coach')).text).toContain('Your coach');
    expect(oldAppRejection({}, refused('rate_limited')).text).toBe('Title');
  });
});
