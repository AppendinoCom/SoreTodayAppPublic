import { describe, expect, it } from 'vitest';
import { blankForms, changedForms } from './pastForms';

const now = new Date(2026, 11, 24, 18, 40, 25);

describe('the forms of a workout done earlier', () => {
  it('open on lifting yesterday evening for a forgotten workout', () => {
    const forms = blankForms('past-workout', now);
    expect(forms.kind).toBe('lifting');
    expect(forms.lifting.startedAt).toBe('2026-12-23T18:00');
    expect(changedForms(forms, { cardio: { time: '45' } }, now).cardio.startedAt).toBe(
      '2026-12-23T18:00',
    );
  });

  it('open on an activity that ended now, its start following its time', () => {
    const forms = blankForms('activity', now);
    expect(forms.kind).toBe('cardio');
    expect(forms.lifting.startedAt).toBe('2026-12-24T17:40');
    expect(changedForms(forms, { cardio: { time: '45' } }, now).cardio.startedAt).toBe(
      '2026-12-24T17:55',
    );
  });

  it('leave a start that was typed alone', () => {
    const typed = changedForms(
      blankForms('activity', now),
      { cardio: { startedAt: '2026-12-24T07:15' } },
      now,
    );
    const { cardio } = changedForms(typed, { cardio: { time: '30' } }, now);
    expect(cardio.startedAt).toBe('2026-12-24T07:15');
  });
});
