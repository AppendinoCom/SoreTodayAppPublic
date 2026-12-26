import { ChevronRight } from 'lucide-react';
import { useState } from 'react';
import type { PlanCheck, PlanCheckWeek } from '../api/types';
import { formatNumber } from '../lib/format';
import { muscleName } from '../stats/words';
import type { TipText } from '../ui/charts/ChartParts';
import { RangeBar } from '../ui/charts/Small';
import { cn } from '../ui/cn';
import { SectionCard } from '../ui/States';
import { Status } from '../ui/Status';
import { setsText, STATUS_WORD } from './checkText';
import { PlaceLink, ROW_LINK, type OpenPlace } from './PlaceLink';
import { placeOfCause } from './places';
import { inSentence, t } from '../text/text';

type Muscle = PlanCheckWeek['muscles'][number];

/** The muscles the goal asks something of. */
export const gradedOf = (week: PlanCheckWeek): Muscle[] =>
  week.muscles.filter((muscle) => muscle.min !== null && muscle.max !== null);

/**
 * The day with too many sets of a muscle where its week is within the range: without it the state
 * of the muscle would contradict its bar. Null where the bar says it all.
 */
export function crowdedDayOf(entry: Muscle, week: PlanCheckWeek): string | null {
  const { sets, min, max, status } = entry;
  const isInRange = min !== null && max !== null && sets >= min && sets <= max;
  if (!isInRange || status === null || status === 'on_target') return null;
  const setsOn = (day: PlanCheckWeek['days'][number]) =>
    day.muscles.find((each) => each.muscle === entry.muscle)?.sets ?? 0;
  const [most] = [...week.days].sort((a, b) => setsOn(b) - setsOn(a));
  return most ? t('{sets} on {day}', { sets: setsText(setsOn(most)), day: most.name }) : null;
}

const rangeText = ({ min, max }: Muscle, isSession: boolean): string =>
  isSession
    ? t('up to {sets}', { sets: formatNumber(max ?? 0) })
    : `${formatNumber(min ?? 0)}–${formatNumber(max ?? 0)}`;

const tipOf = (entry: Muscle, isSession: boolean): TipText => ({
  title: muscleName(entry.muscle),
  rows: [
    {
      name: isSession ? t('Sets') : t('Sets a week'),
      color: 'var(--ac)',
      value: formatNumber(entry.sets),
    },
    { name: t('For your goal'), color: '', value: rangeText(entry, isSession) },
  ],
});

/** What feeds a muscle, most first; each opens its exercise. */
function Feeding({
  entry,
  week,
  check,
  opens,
}: Pick<MuscleRowProps, 'entry' | 'week' | 'check' | 'opens'>) {
  const isSession = check.subject.kind === 'routine';
  if (entry.causes.length === 0)
    return (
      <p className="text-[13px] text-mu">
        {t('Nothing in this plan trains {muscle}.', {
          muscle: inSentence(muscleName(entry.muscle)),
        })}
      </p>
    );
  const dayName = (id: string) => week.days.find((day) => day.day_id === id)?.name ?? '';
  const crowded = isSession ? null : crowdedDayOf(entry, week);
  return (
    <>
      {crowded && (
        <p className="pb-1 text-[13px]">
          {t('{setsOnDay}: too many for one session.', { setsOnDay: crowded })}
        </p>
      )}
      <ul className="max-w-xl">
        {entry.causes.map((cause, index) => (
          // A cycle trains the same day more than once.
          <li
            key={index}
            className="relative flex items-baseline gap-3 py-1 text-[13px] hover:bg-hover"
          >
            <PlaceLink
              place={placeOfCause(cause, week.week_number)}
              opens={opens}
              className={cn(ROW_LINK, 'min-w-0 flex-1 truncate')}
            >
              {check.exercise_names[cause.exercise_id]}
              {!isSession && <span className="text-mu"> · {dayName(cause.day_id)}</span>}
            </PlaceLink>
            <span className="shrink-0 tabular-nums">{setsText(cause.sets)}</span>
          </li>
        ))}
      </ul>
      <p className="mt-1 text-xs text-mu">{t('Helper muscles count part of a set.')}</p>
    </>
  );
}

interface MuscleRowProps {
  entry: Muscle;
  week: PlanCheckWeek;
  check: PlanCheck;
  opens: OpenPlace;
  /** The end of the bars. */
  top: number;
  isOpen: boolean;
  onToggle: () => void;
}

/** A muscle against its range; it opens what feeds it. */
function MuscleRow({ top, isOpen, onToggle, ...about }: MuscleRowProps) {
  const { entry, check } = about;
  const isSession = check.subject.kind === 'routine';
  const state = STATUS_WORD[entry.status ?? 'on_target'];
  return (
    <>
      <tr className={cn('relative hover:bg-hover', !isOpen && 'border-b border-line')}>
        <td className="py-2 pr-2">
          <button
            type="button"
            aria-expanded={isOpen}
            className={cn(ROW_LINK, 'flex w-full items-center gap-1')}
            onClick={onToggle}
          >
            <ChevronRight
              size={14}
              className={cn('shrink-0 text-li', isOpen && 'rotate-90')}
              aria-hidden
            />
            <span className="truncate">{muscleName(entry.muscle)}</span>
          </button>
        </td>
        <td className="py-2">
          <RangeBar
            value={entry.sets}
            range={[entry.min ?? 0, entry.max ?? 0]}
            top={top}
            tip={tipOf(entry, isSession)}
          />
        </td>
        <td className="py-2 text-right tabular-nums">{formatNumber(entry.sets)}</td>
        <td className="hidden py-2 text-right tabular-nums text-mu lg:table-cell">
          {rangeText(entry, isSession)}
        </td>
        <td className="py-2 pl-3 lg:pl-5">
          <Status tone={state.tone}>
            <span className="max-lg:sr-only">{state.word}</span>
          </Status>
        </td>
      </tr>
      {isOpen && (
        <tr className="border-b border-line">
          <td colSpan={5} className="pb-3 pl-[18px]">
            <Feeding {...about} />
          </td>
        </tr>
      )}
    </>
  );
}

const MuscleHead = ({ range }: { range: string }) => (
  <thead className="text-left text-xs text-mu">
    <tr className="border-b border-line">
      <th className="w-28 py-2 font-normal lg:w-36">{t('Muscle')}</th>
      <th>
        <span className="sr-only">{t('Against the range')}</span>
      </th>
      <th className="w-12 py-2 text-right font-normal">{t('Sets')}</th>
      <th className="hidden w-24 py-2 text-right font-normal lg:table-cell">{range}</th>
      <th className="w-6 lg:w-36">
        <span className="sr-only">{t('How it is')}</span>
      </th>
    </tr>
  </thead>
);

/** Each graded muscle as a bar over the range of the goal. */
export function MuscleSets({
  about,
  ...shown
}: {
  week: PlanCheckWeek;
  check: PlanCheck;
  opens: OpenPlace;
  /** `week 3`, where the plan has more than one. */
  about: string | undefined;
}) {
  const [open, setOpen] = useState<string | null>(null);
  const isSession = shown.check.subject.kind === 'routine';
  // One session is not asked to train every muscle.
  const muscles = gradedOf(shown.week).filter(({ sets }) => !isSession || sets > 0);
  const top = Math.max(...muscles.map((entry) => Math.max(entry.sets, entry.max ?? 0))) * 1.05;
  const title = isSession ? t('Sets per muscle') : t('Weekly sets per muscle');
  return (
    <SectionCard title={about ? `${title}, ${about}` : title}>
      <table className="w-full table-fixed text-[13.5px] lg:-mt-3" aria-label={title}>
        <MuscleHead range={isSession ? t('In a session') : t('For your goal')} />
        <tbody>
          {muscles.map((entry) => {
            const isOpen = open === entry.muscle;
            return (
              <MuscleRow
                key={entry.muscle}
                {...{ entry, top, isOpen, ...shown }}
                onToggle={() => setOpen(isOpen ? null : entry.muscle)}
              />
            );
          })}
        </tbody>
      </table>
      <p className="mt-2 text-xs text-mu">
        {isSession
          ? t('Shaded: up to where more sets in one session add little.')
          : t('Shaded: the range for your goal.')}
      </p>
    </SectionCard>
  );
}
