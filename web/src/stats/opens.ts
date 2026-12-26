import { useMemo } from 'react';
import { useAuth } from '../auth/AuthProvider';
import type { BarPoint } from '../ui/charts/BarChart';
import type { Opens } from '../ui/charts/ChartParts';
import { bucketNames, isMonthly, type DaySpan, type Stretch } from './period';
import { usePeriod } from './useStats';
import { t } from '../text/text';

/** Where the marks of the charts lead, each with the words the value box says it in. */

export type { DaySpan } from './period';

const encoded = encodeURIComponent;

export const musclePath = (muscle: string) => `/progress/muscles/${encoded(muscle)}`;
export const exercisePath = (id: string) => `/progress/exercises/${encoded(id)}`;
export const workoutPath = (id: string) => `/progress/history/${encoded(id)}`;
export const historyPath = ({ from, to }: DaySpan) =>
  `/progress?view=history&from=${from}&to=${to}`;

/** `link` carries the picked period along. */
export function opensWith(link: (path: string) => string) {
  const opens = (path: string, text: string): Opens & { to: string } => ({ to: link(path), text });
  return {
    workout: (id: string) => opens(workoutPath(id), t('Opens the workout')),
    exercise: (id: string) => opens(exercisePath(id), t('Opens the exercise')),
    muscle: (muscle: string) => opens(musclePath(muscle), t('Opens the muscle')),
    /** The muscle with one of its days, weeks or months picked. */
    muscleIn: (muscle: string, from: string, by: Stretch) =>
      opens(
        `${musclePath(muscle)}?in=${from}`,
        t(
          '{by, select, day{Opens this day of the muscle} month{Opens this month of the muscle} other{Opens this week of the muscle}}',
          { by },
        ),
      ),
    /** The history narrowed to a week or a month. */
    history: (span: DaySpan, isMonth: boolean) =>
      opens(
        historyPath(span),
        isMonth ? t('Opens the workouts of this month') : t('Opens the workouts of this week'),
      ),
    /** A day: its only workout, or the history narrowed to it. */
    day: (day: string, ids: readonly string[]) => {
      const [only] = ids;
      return only !== undefined && ids.length === 1
        ? opens(workoutPath(only), t('Opens the workout'))
        : opens(historyPath({ from: day, to: day }), t('Opens the workouts of this day'));
    },
    weighIn: (day: string) => opens(`/body?day=${day}`, t('Shows the weigh-in in the list')),
    measurement: (kind: string, day: string) =>
      opens(
        `/body?view=measurements&measure=${encoded(kind)}&day=${day}`,
        t('Shows the measurement in its list'),
      ),
  };
}

export type OpensOf = ReturnType<typeof opensWith>;

/** Where marks lead on this page; a coach has no page of a client's body. */
export function useOpens(): OpensOf & { hasBody: boolean } {
  const { link } = usePeriod();
  const hasBody = useAuth().activeClient === null;
  return useMemo(() => ({ ...opensWith(link), hasBody }), [link, hasBody]);
}

/** The columns of the weeks or months of a series; the one that ends with the period still runs. */
export function bucketPoints<B extends DaySpan>(
  buckets: readonly B[],
  end: string,
  valuesOf: (bucket: B, index: number) => readonly number[],
  opensOf: (bucket: B, isMonth: boolean, index: number) => Opens | undefined,
): BarPoint[] {
  const names = bucketNames(buckets);
  const isMonth = isMonthly(buckets);
  return buckets.map((bucket, index) => {
    const isOpen = index === buckets.length - 1 && bucket.to === end;
    return {
      key: bucket.from,
      label: names[index]?.label ?? '',
      title: names[index]?.title ?? '',
      values: valuesOf(bucket, index),
      isOpen,
      note: isOpen ? t('So far') : undefined,
      opens: opensOf(bucket, isMonth, index),
    };
  });
}
