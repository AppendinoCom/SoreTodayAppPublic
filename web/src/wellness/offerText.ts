import type { ReadinessToday } from '../api/types';
import { t } from '../text/text';

/** The day's Readiness offer in the app's words (readiness_offer_notice.dart). */

export type Offer = NonNullable<ReadinessToday['offer']>;
export type Choice = Offer['choices'][number];

const TITLES: Record<Offer['kind'], string> = {
  hold: t('Keep your weights today?'),
  lighter: t('Lighter today?'),
  restFirst: t('Easier today?'),
  cardio: t('Easier cardio today?'),
};

const BODIES: Record<Offer['kind'], (cardio: string) => string> = {
  hold: () =>
    t('Same weights as last time on every lift. Sets, reps and cardio as planned. Just for today.'),
  lighter: () =>
    t(
      'One set fewer on each exercise with three or more, one more rep in reserve where the plan sets RIR, no added weight, and easier cardio. Just for today.',
    ),
  restFirst: () =>
    t('Rest today, or keep the session and make it lighter. Your plan stays as it is.'),
  cardio: (name) =>
    t('{name} at an easy pace (zone 2) and about a quarter shorter. Just for today.', { name }),
};

/** What the body adds when the score is not fully sure. */
const NOTES: Partial<Record<Offer['confidence'], string>> = {
  learning: t('Your normal is still being learned.'),
  checkInOnly: t('From your check-in.'),
};

export const offerText = ({ kind, confidence }: Offer, session: string) => ({
  title: TITLES[kind],
  body: BODIES[kind](session),
  note: NOTES[confidence] ?? null,
});

const LABELS: Record<Choice, string> = {
  hold: t('Keep weights'),
  lighter: t('Go lighter'),
  move: t('Move it'),
  rest: t('Rest today'),
  asPlanned: t('Train as planned'),
};

export function choiceLabel(kind: Offer['kind'], choice: Choice): string {
  if (kind === 'cardio' && choice === 'lighter') return t('Make it easier');
  if (kind === 'cardio' && choice === 'asPlanned') return t('As planned');
  return LABELS[choice];
}

/** What is said once an answer is in; null for training as planned. */
export function answeredNotice(kind: Offer['kind'], choice: Choice, session: string) {
  const said: Record<Choice, string | null> = {
    hold: t('{session}: weights kept for today', { session }),
    lighter:
      kind === 'cardio'
        ? t('Cardio made easier for today')
        : t('{session} made lighter for today', { session }),
    move: t('{session} moved to tomorrow', { session }),
    rest: t('Rest day noted'),
    asPlanned: null,
  };
  return said[choice];
}

/** The session the offer is about: the first lifting left, else the cardio. */
export const sessionName = (
  { lifting, cardio }: Pick<ReadinessToday, 'lifting' | 'cardio'>,
  other: string,
): string => (lifting ? lifting.name : cardio?.name) ?? other;

const easedLine = (
  { choice, cardio_only: isCardio }: NonNullable<ReadinessToday['answer']>,
  name: string,
): string => {
  if (choice === 'hold') return t('{name}: same weights as last time, today only.', { name });
  return isCardio
    ? t('{name} is easier today.', { name })
    : t('{name} is lighter today.', { name });
};

/**
 * The line in place of the day's advice once the offer is answered; null for training as planned,
 * and once a workout took the answer: from then on the workout says what changed. With nothing left
 * today nothing is lighter either, but for the Smart workout about to be made (`smart`).
 */
export function answeredLine(
  day: ReadinessToday | undefined,
  other: string,
  smart = false,
): string | null {
  if (!day?.answer) return null;
  const isLeft = day.lifting !== null || day.cardio !== null;
  const name = sessionName(day, other);
  switch (day.answer.choice) {
    case 'move':
      return t('Moved to tomorrow.');
    case 'rest':
      return isLeft
        ? t('Resting today. {name} stays in your plan.', { name })
        : t('Resting today.');
    case 'asPlanned':
      return null;
    default:
      return day.has_started || !(isLeft || smart) ? null : easedLine(day.answer, name);
  }
}
