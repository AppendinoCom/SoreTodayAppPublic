import { CalendarCheck, CalendarDays, SlidersHorizontal } from 'lucide-react';
import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { WeekPlan } from '../../api/types';
import { suggestionText, WeekBar, weekLine } from '../../cardio/CardioWeek';
import type { CardioActivity, CardioWeek } from '../../cardio/types';
import { NoticeLine } from '../../ui/NoticeLine';
import { newItemPath } from './planWeek';
import { cardioMinutesOf, isOffered, liftingText, zonesText } from './weekText';
import { rich } from '../../text/rich';
import { t } from '../../text/text';

/** What the planner can do for the week now. */
export type PlannerStep = 'none' | 'setup' | 'accept' | 'again';

/** The planner plans this week alone, and only for who plans it on their own. */
export function plannerStep(week: WeekPlan, canPlan: boolean): PlannerStep {
  if (!canPlan || !week.is_current || week.is_managed) return 'none';
  if (week.is_accepted) return 'again';
  if (!week.setup.is_done) return 'setup';
  return isOffered(week) ? 'accept' : 'none';
}

/** What the planner offers, said once over the week: setting it up, or the plan to look over. */
export function PlannerNotice({
  step,
  isBusy,
  onSetup,
  onAccept,
}: {
  step: PlannerStep;
  isBusy: boolean;
  onSetup: () => void;
  onAccept: () => void;
}) {
  if (step === 'setup')
    return (
      <NoticeLine
        icon={CalendarDays}
        ruled
        className="mb-5"
        actions={
          <button type="button" className="btn btn-secondary btn-sm" onClick={onSetup}>
            {t('Plan my week')}
          </button>
        }
      >
        {t(
          "Lifting, cardio and rest days placed so hard sessions don't collide and every muscle gets time to recover.",
        )}
      </NoticeLine>
    );
  if (step !== 'accept') return null;
  return (
    <NoticeLine
      icon={CalendarCheck}
      tone="ac"
      ruled
      className="mb-5"
      actions={
        <button type="button" className="btn btn-primary" disabled={isBusy} onClick={onAccept}>
          {t('Use this plan')}
        </button>
      }
    >
      {t(
        'Here is a plan for the rest of this week. Look it over, then use it. You can change any day later.',
      )}
    </NoticeLine>
  );
}

function Figure({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div className="flex min-w-0 flex-wrap items-center gap-x-2.5 gap-y-1">
      <dt className="font-semibold">{label}</dt>
      <dd className="flex min-w-0 items-center gap-2.5 tabular-nums text-mu">{children}</dd>
    </div>
  );
}

/** The week in numbers: lifting, cardio against its target and the time in zones. */
function WeekFigures({ week }: { week: WeekPlan }) {
  const { totals } = week;
  const cardio = cardioMinutesOf(totals);
  const zones = zonesText(totals);
  const hasCardio =
    cardio.target_minutes !== null || cardio.done_minutes + cardio.planned_minutes > 0;
  return (
    <dl className="flex min-w-0 flex-1 basis-80 flex-wrap items-center gap-x-8 gap-y-2 text-[13px]">
      <Figure label={t('Lifting')}>{liftingText(totals)}</Figure>
      {hasCardio && (
        <Figure label={t('Cardio')}>
          <WeekBar week={cardio} className="w-16 shrink-0 lg:w-32" />
          <span>{weekLine(cardio)}</span>
        </Figure>
      )}
      {zones && <Figure label={t('Time in zones')}>{zones}</Figure>}
      {week.week_kind !== 'normal' && <dd className="text-mu">{t('Easy week of your program')}</dd>}
    </dl>
  );
}

/** The cardio the week lacks, where the planner does not fill it. */
export interface CardioHint {
  suggestion: NonNullable<CardioWeek['suggestion']>;
  activities: readonly CardioActivity[];
  /** The day it would go on. */
  day: string;
}

function Suggested({ hint }: { hint: CardioHint }) {
  return (
    <p className="text-[13px] text-mu">
      {rich(
        'Suggested: <a>{suggestion}</a>',
        {
          a: (text) => (
            <Link className="link" to={newItemPath(hint.day, hint.suggestion)}>
              {text}
            </Link>
          ),
        },
        { suggestion: suggestionText(hint.suggestion, hint.activities) },
      )}
    </p>
  );
}

/** The figures of the week with what the planner does with the rest of it. */
export function WeekSummary({
  week,
  step,
  hint,
  isBusy,
  onAgain,
  onSettings,
}: {
  week: WeekPlan;
  step: PlannerStep;
  hint: CardioHint | null;
  isBusy: boolean;
  onAgain: () => void;
  onSettings: () => void;
}) {
  const hasPlanner = step === 'accept' || step === 'again';
  return (
    <section
      aria-label={t('This week in numbers')}
      className="mb-4 flex flex-wrap items-center justify-between gap-x-6 gap-y-2.5"
    >
      <WeekFigures week={week} />
      {hint && <Suggested hint={hint} />}
      {hasPlanner && (
        <div className="flex items-center gap-2">
          {step === 'again' && (
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              disabled={isBusy}
              onClick={onAgain}
            >
              {t('Plan the rest again')}
            </button>
          )}
          <button
            type="button"
            className="btn btn-ghost btn-icon"
            aria-label={t('Planner settings')}
            title={t('Planner settings')}
            onClick={onSettings}
          >
            <SlidersHorizontal size={15} />
          </button>
        </div>
      )}
    </section>
  );
}
