import { CalendarClock } from 'lucide-react';
import { useEffect, useState } from 'react';
import type { RunDayRef, TodayPlan } from '../../api/types';
import { cn } from '../../ui/cn';
import { useNotice } from '../../ui/Notice';
import { NoticeLine } from '../../ui/NoticeLine';
import { dayNameOf, joinNames, leftoverKey, useRunSkips } from '../../programs/runSkips';
import { t } from '../../text/text';

type ProgramToday = NonNullable<TodayPlan['program']>;

/** Situations already acted on by themselves in this tab, so a refetch does not act twice. */
const handled = new Set<string>();

/** With "Carry on" or "Start the next week" set, does that once and says so. */
function useLeftoverAuto(program: ProgramToday, skips: ReturnType<typeof useRunSkips>) {
  const notice = useNotice();
  const leftover = program.leftover;
  const key = leftover ? leftoverKey(program.program_id, program.cycle, leftover.week_number) : '';
  const prompt = leftover?.prompt ?? 'none';
  const first = leftover?.days[0];
  useEffect(() => {
    if (!first || (prompt !== 'carried_on' && prompt !== 'skip_rest') || handled.has(key)) return;
    handled.add(key);
    if (prompt === 'skip_rest') {
      void skips.skip(first, 'rest_of_week', { auto: true, carryOnOnUndo: true });
    } else {
      notice.show(
        t('{unit, select, Cycle{Cycle} other{Week}} {week} goes on with {day}.', {
          unit: skips.unit,
          week: leftover?.week_number,
          day: dayNameOf(first),
        }),
        'info',
      );
      skips.answer(key, true).catch(notice.error);
    }
  }, [first, key, leftover?.week_number, notice, prompt, skips]);
  return key;
}

function LeftoverActions({
  first,
  nextWeek,
  itemKey,
  skips,
}: {
  first: RunDayRef;
  /** The week that starts when the rest is skipped; null at the end of the cycle. */
  nextWeek: number | null;
  itemKey: string;
  skips: ReturnType<typeof useRunSkips>;
}) {
  const notice = useNotice();
  const [busy, setBusy] = useState(false);
  const act = (work: () => Promise<unknown>) => () => {
    setBusy(true);
    work()
      .catch(notice.error)
      .finally(() => setBusy(false));
  };
  const button = (label: string, look: string, work: () => Promise<unknown>) => (
    <button type="button" className={cn('btn btn-sm', look)} disabled={busy} onClick={act(work)}>
      {label}
    </button>
  );
  return (
    <>
      {button(t('Later'), 'btn-ghost', () => skips.answer(itemKey, false))}
      {button(t('Do {day}', { day: dayNameOf(first) }), 'btn-secondary', () =>
        skips.answer(itemKey, true),
      )}
      {button(
        nextWeek === null
          ? t('Finish the program')
          : t('Start {unit, select, Cycle{cycle} other{week}} {week}', {
              unit: skips.unit,
              week: nextWeek,
            }),
        'btn-secondary',
        () => skips.skip(first, 'rest_of_week'),
      )}
    </>
  );
}

/**
 * The app's leftover question (ADR 0007): the week up next began in an earlier calendar week and
 * has days left. "Ask me" asks here; "Carry on" and "Start the next week" act once and say so.
 */
export function LeftoverQuestion({ program }: { program: ProgramToday }) {
  const leftover = program.leftover;
  const skips = useRunSkips(program.program_id);
  const key = useLeftoverAuto(program, skips);
  const first = leftover?.days[0];
  if (!leftover || !first || leftover.prompt !== 'ask') return null;
  const names = joinNames(leftover.days.map(dayNameOf));
  return (
    <NoticeLine
      icon={CalendarClock}
      tone="warn"
      ruled
      className="mb-6"
      data-testid="today-leftover"
      actions={
        <LeftoverActions
          first={first}
          nextWeek={leftover.next_week_day?.week_number ?? null}
          itemKey={key}
          skips={skips}
        />
      }
    >
      <h2 className="inline font-medium">
        {t('{unit, select, Cycle{Cycle} other{Week}} {week} has {days} left.', {
          unit: skips.unit,
          week: leftover.week_number,
          days: names,
        })}
      </h2>{' '}
      <span className="text-mu">{t('A new week has started.')}</span>
    </NoticeLine>
  );
}

/** Skips the program day up next, with an Undo in the notice. */
export function SkipDayButton({ program }: { program: ProgramToday }) {
  const skips = useRunSkips(program.program_id);
  const [busy, setBusy] = useState(false);
  return (
    <button
      type="button"
      className="btn btn-secondary"
      disabled={busy}
      onClick={() => {
        setBusy(true);
        void skips
          .skip({ week_number: program.week_number, day_id: program.day_id }, 'day')
          .finally(() => setBusy(false));
      }}
    >
      {t('Skip')}
    </button>
  );
}
