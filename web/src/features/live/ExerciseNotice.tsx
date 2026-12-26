import { ArrowDownRight, CalendarSync, GraduationCap } from 'lucide-react';
import type { LiveExercise } from '../../api/types';
import { breakText, easyWeekText } from '../../live/sets/tipText';
import { isClosed, isComplete } from '../../live/types';
import { NoticeLine } from '../../ui/NoticeLine';
import { useLivePage } from './livePageContext';

/**
 * What goes for an exercise as a whole, once above its sets: an easy week, or a break behind the
 * lifter. Nothing once the exercise is done with.
 */
export function ExerciseNotice({ exercise }: { exercise: LiveExercise }) {
  const { workout, units } = useLivePage();
  const { easy_week: week, effort_limit: limit, break_days: days } = exercise;
  if (isClosed(exercise) || isComplete(exercise)) return null;
  const place = { className: 'mb-1 text-[13px] lg:pl-[52px]', 'data-testid': 'exercise-notice' };
  if (week)
    return (
      <NoticeLine icon={week === 'deload' ? ArrowDownRight : GraduationCap} {...place}>
        {easyWeekText(week, limit, units.effort)}
      </NoticeLine>
    );
  // The Readiness of the day says already that no weight goes up.
  if (!days || workout.readiness) return null;
  return (
    <NoticeLine icon={CalendarSync} tone="warn" {...place}>
      {breakText(days)}
    </NoticeLine>
  );
}
