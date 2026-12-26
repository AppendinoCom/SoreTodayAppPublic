import { useQueryClient } from '@tanstack/react-query';
import { useCallback } from 'react';
import type { RunDayRef, RunDays, RunDaysSkipped } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { weekName, type PlanUnit } from '../editor/planUnit';
import { todayString } from '../lib/format';
import { usePreferences } from '../prefs/PreferencesProvider';
import { useNotice } from '../ui/Notice';
import { usePlanUnit } from './useProgramDocuments';
import { andList } from '../text/lists';
import { t } from '../text/text';

/** The synced settings of ADR 0007, as the app names them. */
export const LEFTOVER_KEYS = {
  behavior: 'program.weekLeftover',
  answer: 'program.weekLeftoverAnswer',
} as const;

export type LeftoverBehavior = 'ask' | 'carry_on' | 'next_week';

export function leftoverBehaviorOf(raw: unknown): LeftoverBehavior {
  return raw === 'carry_on' || raw === 'next_week' ? raw : 'ask';
}

/** The situation a leftover answer is about: the program, its cycle and the week. */
export function leftoverKey(programId: string, cycle: number, week: number): string {
  return `${programId}:${cycle}:${week}`;
}

type DayRef = Pick<RunDayRef, 'week_number' | 'day_id'>;

export function dayNameOf(day: RunDayRef): string {
  return day.day_name ?? day.day_id;
}

/** "Lower B", "Upper B and Lower B", "Upper B, Lower B and Arms". */
export function joinNames(names: string[]): string {
  return andList(names);
}

function namesIn(view: RunDays, days: DayRef[]): string {
  const all = view.weeks.flatMap((week) => week.days);
  return joinNames(
    days.map((day) => {
      const found = all.find((d) => d.week_number === day.week_number && d.day_id === day.day_id);
      return found ? dayNameOf(found) : day.day_id;
    }),
  );
}

/** What a skip says: what is skipped and what comes next, as the app says it. */
export function skipText(view: RunDaysSkipped, auto: boolean, unit: PlanUnit = 'Week'): string {
  const names = namesIn(view, view.skipped);
  const start = auto
    ? t('A new week started: {names} skipped.', { names })
    : t('{names} skipped.', { names });
  const next = view.next
    ? t('Next: {week} · {day}', {
        week: weekName(unit, view.next.week_number),
        day: dayNameOf(view.next),
      })
    : t('The program is done.');
  return `${start} ${next}`;
}

/** Reads again what shows where a run stands. */
function useSkipsRefresh() {
  const queryClient = useQueryClient();
  return useCallback(
    () =>
      Promise.all(
        [['plan-today'], ['run-days'], ['program-runs'], ['programs'], ['settings']].map(
          (queryKey) => queryClient.invalidateQueries({ queryKey }),
        ),
      ),
    [queryClient],
  );
}

/** Skips, takes skips back and answers the leftover question of the run of `programId`. */
export function useRunSkips(programId: string) {
  const { api } = useAuth();
  const notice = useNotice();
  const { update } = usePreferences();
  const unit = usePlanUnit(programId);
  const path = (end: string) => `/v1/program-runs/${encodeURIComponent(programId)}/${end}`;
  const refresh = useSkipsRefresh();
  const unskip = async (days: DayRef[], carryOn: boolean) => {
    await api.post<RunDays>(path('unskip'), {
      days: days.map((d) => ({ week_number: d.week_number, day_id: d.day_id })),
      carry_on: carryOn,
    });
    await refresh();
  };
  const skip = async (
    day: DayRef,
    scope: 'day' | 'rest_of_week',
    options: { auto?: boolean; carryOnOnUndo?: boolean } = {},
  ) => {
    try {
      const view = await api.post<RunDaysSkipped>(path('skip'), {
        week_number: day.week_number,
        day_id: day.day_id,
        scope,
      });
      await refresh();
      notice.show(skipText(view, options.auto ?? false, unit), 'info', {
        label: t('Undo'),
        onClick: () => {
          unskip(view.skipped, options.carryOnOnUndo ?? false).catch(notice.error);
        },
      });
    } catch (error) {
      notice.error(error);
    }
  };
  /** Makes a day the one up next; a skipped one is taken back ("Do it anyway"). */
  const moveNext = async (day: RunDayRef & { status?: string }) => {
    try {
      await api.post<RunDays>(path('next'), { week_number: day.week_number, day_id: day.day_id });
      await refresh();
      if (day.status === 'skipped')
        notice.show(t('{day} is up next again.', { day: dayNameOf(day) }), 'info');
    } catch (error) {
      notice.error(error);
    }
  };
  const answer = async (key: string, carryOn: boolean) => {
    await update({
      [LEFTOVER_KEYS.answer]: { key, answer: carryOn ? 'carry_on' : 'later', day: todayString() },
    });
    await refresh();
  };
  return { skip, unskip, moveNext, answer, unit };
}
