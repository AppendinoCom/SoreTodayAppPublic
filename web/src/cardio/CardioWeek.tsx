import type { ReactNode } from 'react';
import { formatMinutes } from '../lib/format';
import { usePreferences } from '../prefs/PreferencesProvider';
import { cn } from '../ui/cn';
import { activityName } from './activityName';
import { distanceText } from './details';
import type { CardioActivity, CardioWeek } from './types';
import { t, tc } from '../text/text';

/** `Easy, 30 min on the stationary bike`: the next session that fills the week. */
export function suggestionText(
  { activity, minutes, effort }: NonNullable<CardioWeek['suggestion']>,
  activities: readonly CardioActivity[],
): string {
  const known = activities.find(({ id }) => id === activity);
  return [
    effort === 'hard' ? t('Hard') : t('Easy'),
    formatMinutes(minutes),
    known && activityName(known),
  ]
    .filter(Boolean)
    .join(' · ');
}

/** The minutes of a week's cardio: done, still planned, left and aimed at. */
export type CardioMinutes = Pick<
  CardioWeek,
  'done_minutes' | 'planned_minutes' | 'left_minutes' | 'target_minutes'
>;

/** The week's cardio in one line: `30 of 150 min done · 70 planned · 50 left`. */
export function weekLine(week: CardioMinutes): string {
  if (week.target_minutes === null)
    return week.done_minutes > 0
      ? t('{minutes} min done', { minutes: week.done_minutes })
      : t('None planned in your settings');
  return [
    t('{done} of {target} min done', {
      done: week.done_minutes,
      target: week.target_minutes,
    }),
    week.planned_minutes > 0 && t('{minutes} planned', { minutes: week.planned_minutes }),
    week.left_minutes > 0 && t('{minutes} left', { minutes: week.left_minutes }),
  ]
    .filter(Boolean)
    .join(' · ');
}

/** How much of the week's cardio is done, planned and left, as one bar. */
export function WeekBar({ week, className }: { week: CardioMinutes; className?: string }) {
  const { done_minutes: done, planned_minutes: planned, target_minutes: target } = week;
  if (!target) return null;
  const whole = Math.max(target, done + planned);
  const share = (minutes: number) => `${(minutes / whole) * 100}%`;
  return (
    <div
      role="img"
      aria-label={weekLine(week)}
      className={cn('flex h-1.5 overflow-hidden rounded-full bg-line', className)}
    >
      <span className="bg-bl" style={{ width: share(done) }} />
      <span className="bg-bl opacity-40" style={{ width: share(planned) }} />
    </div>
  );
}

/** How long cardio has been a habit: the weeks with some right before this one. */
export function streakText(weeks: number): string {
  if (weeks === 0) return t('First week');
  return t('{weeks, plural, one{{weeks} week} other{{weeks} weeks}} in a row before this', {
    weeks,
  });
}

function Fact({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div className="flex items-baseline justify-between gap-3 py-1 text-[13px]">
      <dt className="text-mu">{label}</dt>
      <dd className="tabular-nums">{children}</dd>
    </div>
  );
}

/** The minutes and the sessions of the week against its targets. */
function WeekFacts({ week }: { week: CardioWeek }) {
  const { distanceUnit } = usePreferences().prefs;
  return (
    <dl className="mt-2">
      <Fact label={week.is_deload ? t('Target, lighter in a deload week') : t('Target')}>
        {week.target_minutes === null ? t('None') : formatMinutes(week.target_minutes)}
      </Fact>
      <Fact label={tc('minutes', 'Done')}>
        {[
          formatMinutes(week.done_minutes),
          week.done_meters > 0 && distanceText(week.done_meters, distanceUnit),
        ]
          .filter(Boolean)
          .join(' · ')}
      </Fact>
      <Fact label={t('Planned')}>{formatMinutes(week.planned_minutes)}</Fact>
      <Fact label={tc('remaining', 'Left')}>{formatMinutes(week.left_minutes)}</Fact>
      <Fact label={t('Easy sessions')}>
        {t('{done} of {target}', {
          done: week.easy_done,
          target: week.easy_sessions,
        })}
      </Fact>
      {!week.is_easy_start && week.hard_sessions > 0 && (
        <Fact label={t('Hard sessions')}>
          {t('{done} of {target}', {
            done: week.hard_done,
            target: week.hard_sessions,
          })}
        </Fact>
      )}
    </dl>
  );
}

/** What the week still needs, beside a session being planned. */
export function CardioWeekPanel({
  week,
  activities,
  onUse,
}: {
  week: CardioWeek;
  activities: readonly CardioActivity[];
  onUse?: ((suggestion: NonNullable<CardioWeek['suggestion']>) => void) | undefined;
}) {
  const { suggestion } = week;
  return (
    <section aria-label={t('Cardio this week')}>
      <h2 className="border-b border-line pb-2 text-section-title">{t('Cardio this week')}</h2>
      <p className="mt-2 text-xs text-mu">{streakText(week.weeks_in_a_row)}</p>
      <WeekBar week={week} className="mt-2" />
      <WeekFacts week={week} />
      {week.is_easy_start && week.target_minutes !== null && (
        <p className="mt-1 text-xs text-mu">
          {t('Easy sessions only until cardio is a habit again.')}
        </p>
      )}
      {suggestion && onUse && (
        <div className="mt-3 border-t border-line pt-3">
          <p className="text-[13px]">{suggestionText(suggestion, activities)}</p>
          <button
            type="button"
            className="btn btn-secondary btn-sm mt-2"
            onClick={() => onUse(suggestion)}
          >
            {t('Use this')}
          </button>
        </div>
      )}
    </section>
  );
}
