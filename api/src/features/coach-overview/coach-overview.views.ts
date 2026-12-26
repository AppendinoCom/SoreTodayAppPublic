import type { ClientEvent } from '../../engine/coaching/client-overview.js';
import type { ClientSummary, CoachOverview, CoachedClient } from './coach-overview.service.js';

/** The overview as the API sends it, in snake_case. */
export function summaryView(summary: ClientSummary) {
  const { lastWorkout, week, program } = summary;
  return {
    client: summary.client,
    last_workout:
      lastWorkout === null
        ? null
        : {
            id: lastWorkout.id,
            title: lastWorkout.title,
            started_at: lastWorkout.startedAt,
            completed_at: lastWorkout.completedAt,
            records: lastWorkout.records,
          },
    week,
    program:
      program === null
        ? null
        : {
            id: program.id,
            name: program.name,
            cycle: program.cycle,
            week: program.week,
            weeks: program.weeks,
            paused: program.paused,
            starts_on: program.startsOn,
            ends_soon: program.endsSoon,
          },
  };
}

function eventView(event: ClientEvent & { client: CoachedClient }) {
  const common = {
    kind: event.kind,
    at: event.at,
    client: event.client,
    title: event.title,
    workout_id: null,
    records: null,
    planned_id: null,
    day: null,
    program_name: null,
    week_number: null,
  };
  switch (event.kind) {
    case 'workout_finished':
      return { ...common, workout_id: event.workoutId, records: event.records };
    case 'planned_missed':
      return { ...common, planned_id: event.plannedId, day: event.day };
    case 'day_skipped':
      return { ...common, program_name: event.programName, week_number: event.weekNumber };
  }
}

export function overviewView(overview: CoachOverview) {
  return {
    today: overview.today,
    week_start: overview.weekStart,
    clients: overview.clients.map(summaryView),
    feed: overview.feed.map(eventView),
  };
}
