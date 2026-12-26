import { describe, expect, it } from 'vitest';
import { withoutHealthSettings, withoutReadiness } from './health-redaction.js';

describe('health redaction for a coach', () => {
  it('drops the Readiness mark of a workout and keeps the rest', () => {
    const workout = { id: 'w', name: 'Upper', readiness: { level: 'lighter', score: 28 } };
    expect(withoutReadiness(workout)).toEqual({ id: 'w', name: 'Upper', readiness: null });
    expect(workout.readiness).toEqual({ level: 'lighter', score: 28 });
  });

  it('leaves out only the readinessPlan rows of the settings', () => {
    const settings = [
      { key: 'readinessPlan.2026-12-18' },
      { key: 'weightUnit' },
      { key: 'readinessPlanner' },
    ];
    expect(withoutHealthSettings(settings).map((s) => s.key)).toEqual([
      'weightUnit',
      'readinessPlanner',
    ]);
  });
});
