import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';
import type { ReadinessToday } from '../api/types';
import { ReadinessOfferView } from './ReadinessOffer';
import { answeredLine, answeredNotice, sessionName } from './offerText';

const day = (change: Partial<ReadinessToday>): ReadinessToday => ({
  ...{ day: '2026-12-22', offer: null, answer: null, can_change: false, has_started: false },
  ...{ lifting: { name: 'Upper', item_id: null }, cardio: null },
  ...change,
});

const answer = (choice: string, cardio_only = false) =>
  ({ choice, auto: false, cardio_only }) as ReadinessToday['answer'];

const shown = (given: ReadinessToday) =>
  renderToStaticMarkup(
    <ReadinessOfferView day={given} session="Leg day" busy={false} onAnswer={() => undefined} />,
  );

describe('the offer', () => {
  it('says what it would do, how sure it is, and takes the choices of the server', () => {
    const html = shown(
      day({
        offer: {
          ...{ kind: 'lighter', confidence: 'learning' },
          choices: ['lighter', 'move', 'asPlanned'],
        },
      }),
    );
    expect(html).toContain('Lighter today?');
    expect(html).toContain('One set fewer on each exercise with three or more');
    expect(html).toContain('Your normal is still being learned.');
    expect(html.match(/<button[^>]*>([^<]+)/g)).toHaveLength(3);
    expect(html).toContain('Go lighter');
    expect(html).toContain('Train as planned');
  });

  it('is about the cardio by its name when that is all there is', () => {
    const html = shown(
      day({
        offer: { kind: 'cardio', confidence: 'full', choices: ['lighter', 'asPlanned'] },
        lifting: null,
        cardio: { name: null, item_id: 'run' },
      }),
    );
    expect(html).toContain('Leg day at an easy pace (zone 2) and about a quarter shorter.');
    expect(html).toContain('Make it easier');
    expect(html).toContain('As planned');
  });

  it('shows nothing when nothing is asked or answered', () => {
    expect(shown(day({}))).toBe('');
    expect(shown(day({ answer: answer('asPlanned') }))).toBe('');
  });
});

describe('the answer', () => {
  it.each([
    ['lighter', false, 'Upper is lighter today.'],
    ['lighter', true, 'Upper is easier today.'],
    ['hold', false, 'Upper: same weights as last time, today only.'],
    ['move', false, 'Moved to tomorrow.'],
    ['rest', false, 'Resting today. Upper stays in your plan.'],
    ['asPlanned', false, null],
  ])('reads %s (cardio alone: %s) as "%s"', (choice, cardioOnly, line) => {
    expect(answeredLine(day({ answer: answer(choice, cardioOnly) }), '')).toBe(line);
  });

  it('names nothing that is not left today, and is over once the workout began', () => {
    const rest = day({ answer: answer('rest'), lifting: null });
    expect(answeredLine(rest, 'Leg day')).toBe('Resting today.');
    for (const choice of ['lighter', 'hold'])
      expect(answeredLine(day({ answer: answer(choice), lifting: null }), 'Leg day')).toBeNull();
    const smart = day({ answer: answer('lighter'), lifting: null });
    expect(answeredLine(smart, 'Smart workout', true)).toBe('Smart workout is lighter today.');
    const begun = day({ answer: answer('lighter'), has_started: true });
    expect(answeredLine(begun, '')).toBeNull();
  });

  it('can be changed only while the day may still ask', () => {
    const lighter = day({ answer: answer('lighter') });
    expect(shown(lighter)).not.toContain('Change');
    expect(shown({ ...lighter, can_change: true })).toContain('Change');
  });

  it('is said in a notice', () => {
    expect(answeredNotice('cardio', 'lighter', 'Run')).toBe('Cardio made easier for today');
    expect(answeredNotice('restFirst', 'lighter', 'Upper')).toBe('Upper made lighter for today');
    expect(sessionName({ lifting: { name: null, item_id: 'x' }, cardio: null }, 'Lift')).toBe(
      'Lift',
    );
  });
});
