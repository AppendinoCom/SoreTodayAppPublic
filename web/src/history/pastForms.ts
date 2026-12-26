import { parseTime } from '../cardio/amounts';
import type { CardioLogForm } from '../cardio/cardioLog';
import { toLocalInput } from '../lib/format';
import type { PastWorkoutForm } from './pastWorkout';

export type PastKind = 'lifting' | 'cardio';

/** What the dialog of a workout done earlier holds, for both kinds at once. */
export interface PastForms {
  kind: PastKind;
  lifting: PastWorkoutForm;
  cardio: CardioLogForm;
  /** It ended just now, so its start follows its length, until a start is typed. */
  endsNow: boolean;
}

/** How a form opens: a workout forgotten earlier, or an activity of today that just ended. */
export type PastOpening = 'past-workout' | 'activity';

const before = (now: Date, seconds: number): string =>
  toLocalInput(new Date(now.getTime() - seconds * 1000).toISOString());

/** The starts of a workout that ended now, by how long it is said to have taken. */
function started(forms: PastForms, now: Date): PastForms {
  if (!forms.endsNow) return forms;
  const { lifting, cardio } = forms;
  return {
    ...forms,
    lifting: { ...lifting, startedAt: before(now, (Number(lifting.minutes) || 0) * 60) },
    cardio: { ...cardio, startedAt: before(now, parseTime(cardio.time) ?? 0) },
  };
}

/** Yesterday evening: the likeliest forgotten workout. */
function yesterdayEvening(now: Date): string {
  const yesterday = new Date(now.getTime() - 24 * 3_600_000);
  yesterday.setHours(18, 0, 0, 0);
  return toLocalInput(yesterday.toISOString());
}

export function blankForms(opening: PastOpening, now: Date): PastForms {
  const isActivity = opening === 'activity';
  const startedAt = yesterdayEvening(now);
  return started(
    {
      kind: isActivity ? 'cardio' : 'lifting',
      lifting: { name: '', routineId: '', startedAt, minutes: '60' },
      cardio: { activity: 'run', name: '', startedAt, time: '', distance: '', details: {} },
      endsNow: isActivity,
    },
    now,
  );
}

type FormChange = {
  lifting?: Partial<PastWorkoutForm>;
  cardio?: Partial<CardioLogForm>;
};

/** The forms with what was just typed. */
export function changedForms(old: PastForms, change: FormChange, now: Date): PastForms {
  const startedAt = change.lifting?.startedAt ?? change.cardio?.startedAt;
  return started(
    {
      ...old,
      lifting: { ...old.lifting, ...change.lifting },
      cardio: { ...old.cardio, ...change.cardio },
      endsNow: old.endsNow && startedAt === undefined,
    },
    now,
  );
}
