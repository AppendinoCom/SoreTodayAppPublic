import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import {
  defaultPrefs,
  favouriteOf,
  plansCardio,
  prefsOf,
  storedPrefs,
  withSkipped,
  type TrainingGoal,
} from '../../engine/cardio/prefs.js';

interface SharedCase {
  name: string;
  goal: TrainingGoal;
  json: unknown;
  stored: Record<string, unknown>;
  plans_cardio: boolean;
  favourite: string | null;
}

// The app is the reference: app/lib/domain/cardio/cardio_prefs.dart reads the same file.
const { cases } = JSON.parse(
  readFileSync(new URL('../../../../fixtures/cardio-prefs.json', import.meta.url), 'utf8'),
) as { cases: SharedCase[] };

describe('the cardio settings (shared cases with the app)', () => {
  it.each(cases)('reads $name for $goal', ({ goal, json, stored, plans_cardio, favourite }) => {
    const prefs = prefsOf(json, goal);
    expect(storedPrefs(prefs)).toEqual(stored);
    expect(plansCardio(prefs)).toBe(plans_cardio);
    expect(favouriteOf(prefs)).toBe(favourite);
  });

  it('forget the preferred activity the lifter no longer does', () => {
    const base = defaultPrefs('loseFat');
    const prefs = {
      ...base,
      standalone: { ...base.standalone, activity: 'run' as const },
      afterLifting: { ...base.afterLifting, activity: 'bike' as const },
    };
    const changed = withSkipped(prefs, ['swim', 'run']);
    expect(changed.skipped).toEqual(['run', 'swim']);
    expect(changed.standalone.activity).toBeNull();
    expect(changed.afterLifting.activity).toBe('bike');
  });
});
