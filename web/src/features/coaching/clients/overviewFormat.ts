import type { CoachClientSummary, CoachFeedEvent } from '../../../api/types';
import { clientDayPath, clientPath, clientWorkoutPath } from '../../../coaching/clientPlace';
import { personLabel } from '../../../coaching/coachingFormat';
import { dayString, formatDateTime, formatDay } from '../../../lib/format';
import { planText, routineText } from '../../../text/planTexts';
import { t } from '../../../text/text';

/**
 * "Week 3 of 8 · cycle 2", "Week 3 of 8", or "Week 3" for a program without set weeks;
 * "Starts Mon 28 Dec" for a run that has not begun.
 */
export function programWeek(program: NonNullable<CoachClientSummary['program']>): string {
  if (program.starts_on !== null) return t('Starts {day}', { day: formatDay(program.starts_on) });
  const week =
    program.weeks === null
      ? t('Week {week}', { week: program.week })
      : t('Week {week} of {weeks}', { week: program.week, weeks: program.weeks });
  return program.cycle > 1 ? t('{week} · cycle {cycle}', { week, cycle: program.cycle }) : week;
}

/** "2 of 3": workouts done against sessions planned this week; "2" with nothing planned. */
export function weekDone(week: CoachClientSummary['week']): string {
  return week.planned > 0
    ? t('{done} of {planned}', { done: week.done, planned: week.planned })
    : String(week.done);
}

export function lastWorkoutDay(summary: CoachClientSummary): string {
  return summary.last_workout === null
    ? t('No workouts yet')
    : formatDay(dayString(new Date(summary.last_workout.started_at)));
}

/** One line of the activity feed. */
export function feedText(event: CoachFeedEvent): string {
  const client = personLabel(event.client);
  if (event.kind === 'workout_finished') {
    const records = Math.max(event.records ?? 0, 0);
    return event.title === null
      ? t(
          '{records, plural, =0{{client} finished a workout} one{{client} finished a workout · {records} record} other{{client} finished a workout · {records} records}}',
          { client, records },
        )
      : t(
          '{records, plural, =0{{client} finished {title}} one{{client} finished {title} · {records} record} other{{client} finished {title} · {records} records}}',
          { client, title: routineText(event.title), records },
        );
  }
  if (event.kind === 'day_skipped') {
    return t('{client} skipped Week {week} · {day} of {program}', {
      client,
      week: event.week_number ?? '?',
      day: event.title === null ? t('a day') : planText(event.title),
      program: event.program_name ?? t('their program'),
    });
  }
  return event.title === null
    ? t('{client} missed a planned session', { client })
    : t('{client} missed {title}', { client, title: routineText(event.title) });
}

/**
 * When an event of the feed happened: the finish time of a workout, or the day a missed session
 * was planned for. A missed session's `at` is the end of that day in UTC, which in a zone east of
 * UTC is already the next morning, so it is never shown.
 */
export function feedWhen(event: CoachFeedEvent): string {
  if (event.kind === 'planned_missed' && event.day !== null)
    return t('Planned {day}', { day: formatDay(event.day) });
  if (event.kind === 'day_skipped')
    return t('Skipped {dateTime}', { dateTime: formatDateTime(event.at) });
  return t('Finished {dateTime}', { dateTime: formatDateTime(event.at) });
}

/** What an event of the feed opens: the workout, the day a session was missed, or the client. */
export function feedPath({ client, workout_id: workout, kind, day }: CoachFeedEvent): string {
  if (workout !== null) return clientWorkoutPath(client.user_id, workout);
  if (kind === 'planned_missed' && day !== null) return clientDayPath(client.user_id, day);
  return clientPath(client.user_id);
}
