import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/run/run_progress.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/domain/week_planner/cardio_rebalance.dart';
import 'package:soretoday/domain/week_planner/lighter_day.dart';
import 'package:soretoday/domain/week_planner/load_forecast.dart';
import 'package:soretoday/domain/week_planner/planner_input.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/week_planner/program_proposals.dart';
import 'package:soretoday/domain/week_planner/program_week.dart';
import 'package:soretoday/domain/week_planner/strength_sources.dart';
import 'package:soretoday/domain/week_planner/week_actuals.dart';
import 'package:soretoday/domain/week_planner/week_progress.dart';

import '../domain/cardio/shared_cases.dart';
import '../domain/stats/progress_cases.dart';
import 'shared_week.dart';

/// Working out the cases of `fixtures/week-progress.json`.

/// A case of `weeks`: where the week stands against its log.
Json weekProgressOf(Json shared, Json json) {
  final exercises = exercisesOf(shared);
  final now = DateTime.parse(json['now']! as String);
  final today = CalendarDay.of(now);
  final log = workoutsOf(json);
  final cardio = cardioActivities(log, exercises);
  final items = casesOf(json, 'items').map(sharedItem).toList();
  final actuals = weekActuals(
    anyDay: today,
    workouts: log,
    exercises: exercises,
    cardio: cardio,
  );
  final ids = {for (final workout in log) workout.id};
  PlannedStatus status(PlannedSession item) =>
      statusOf(item, today: today, actual: actuals[item.day], startedIds: ids);
  final target = json['target'] as int?;
  final shown = target == null
      ? items
      : rebalanceCardio(
          items,
          today: today,
          target: target,
          doneMinutes: actuals.values.fold(0, (s, d) => s + d.cardioMinutes),
          sessionMinutes: json['session_minutes']! as int,
          isDone: (item) => status(item) == PlannedStatus.done,
          isGone: (item) =>
              item.isAfterLifting &&
              (actuals[item.day]?.lifted ?? false) &&
              !(actuals[item.day]?.didAfterLifting ?? false),
        );
  return {
    'status': {for (final item in items) item.id: status(item).name},
    'shown': {
      for (final (index, item) in shown.indexed)
        if (item.minutes != items[index].minutes) item.id: item.minutes,
    },
    'totals': _totals(weekTotals(shown, actuals, cardioTarget: target)),
    'done': [
      for (final day in actuals.values)
        if (day.lifted || day.didCardio) _done(day.asDone),
    ],
    'forecast': {
      for (final day in today.week)
        if (day.isAfter(today))
          day.toIso(): _parts(day, items, log, exercises, now, cardio, ids),
    },
  };
}

Json _done(DoneDay day) => {
  'day': day.day.toIso(),
  'strength': day.strength == null ? null : loadJson(day.strength!),
  'cardio': day.cardioCount,
  'hard': day.hardCardio,
};

Json _totals(WeekTotals totals) => {
  'strength_planned': totals.strengthPlanned,
  'strength_done': totals.strengthDone,
  'cardio_planned': totals.cardioPlanned,
  'cardio_done': totals.cardioDone,
  'work_sets': totals.workSets,
  'cardio_minutes_planned': totals.cardioMinutesPlanned,
  'cardio_minutes_done': totals.cardioMinutesDone,
  'cardio_minutes_target': totals.cardioTargetMinutes,
  'zone2_minutes_planned': totals.zone2MinutesPlanned,
  'zone_minutes_done': totals.zoneMinutesDone,
};

String _parts(
  CalendarDay day,
  List<PlannedSession> items,
  List<Workout> log,
  Map<String, Exercise> exercises,
  DateTime now,
  List<CardioActivity> cardio,
  Set<String> ids,
) {
  final parts = PartsForecast.of(
    forecastOn(
      day,
      workouts: log,
      exercises: exercises,
      plans: items,
      now: now,
      cardio: cardio,
      workoutIds: ids,
    ),
  );
  return '${parts.legs.name}, ${parts.upper.name}';
}

RunProgress _progress(Json program, Iterable<(int, String)> done) =>
    RunProgress(ProgramRun(program: Program.fromJson(program), cycle: 1), [
      for (final (index, (week, dayId)) in done.indexed)
        Workout(
          id: 'done-$index',
          startedAt: DateTime(2026, 11, 1 + index),
          completedAt: DateTime(2026, 11, 1 + index, 1),
          position: ProgramPosition(
            programId: 'p',
            cycle: 1,
            weekNumber: week,
            dayId: dayId,
          ),
        ),
    ]);

List<DayMove> _moves(Json json) => [
  for (final move in casesOf(json, 'moves')) DayMove.fromJson(move),
];

/// A case of `candidates`: the program days still to train.
List<Json> programCandidatesOf(Json shared, Json json) {
  final progress = _progress(
    {...shared['program']! as Json, 'schedule': ?json['schedule']},
    [
      for (final at in json['finished']! as List<Object?>)
        if ((at! as String).split('/') case [final week, final day])
          (int.parse(week), day),
    ],
  );
  return programCandidates(
    progress,
    exercisesOf(shared),
    moves: _moves(json),
    today: CalendarDay.parse(json['today']! as String),
  ).map(_candidate).toList();
}

Json _candidate(StrengthCandidate candidate) => {
  'plan': candidate.plan.toJson(),
  'load': loadJson(candidate.load),
  'minutes': candidate.minutes,
  'reason': candidate.reason.name,
  'title': candidate.title,
  'weekday': candidate.weekday,
};

/// A case of `routine_weeks`: the days of the week after its moves and
/// the sessions they ask for.
Json routineWeekOf(Json shared, Json json) {
  final today = CalendarDay.parse(json['today']! as String);
  final plan = WeekPlan.fromJson(json['by_weekday']! as Json);
  final moves = _moves(json);
  final days = Program.fromJson(shared['program']! as Json).days;
  return {
    'days': [
      for (final day in weekSchedule(plan, moves, today))
        {
          'day': day.day.toIso(),
          'routine_id': day.routineId,
          'moved_from': day.movedFrom?.toIso(),
          'moved_to': day.movedTo?.toIso(),
        },
    ],
    'may_move_to': [
      for (final to in today.week)
        if (canMove(from: today.week.first, to: to, today: today)) to.toIso(),
    ],
    'candidates': routineCandidates(
      plan: plan,
      moves: moves,
      routines: {
        for (final day in days)
          day.id: Routine(id: day.id, name: day.name, slots: day.slots),
      },
      exercises: exercisesOf(shared),
      today: today,
    ).map(_candidate).toList(),
  };
}

/// A case of `proposals`: what is offered about the program days.
List<Json> proposalsOf(Json shared, Json json) {
  final today = CalendarDay.parse(json['today']! as String);
  final progress = _progress(
    {...shared['program']! as Json, 'schedule': shared['schedule']},
    [for (final day in json['trained']! as List<Object?>) (1, day! as String)],
  );
  return [
    for (final proposal in proposalsFor(
      today: today,
      slots: programSlots(progress, const [], today, exercisesOf(shared)),
      activities: casesOf(json, 'activities').map(sharedItem).toList(),
    ))
      {
        'kind': proposal.kind.name,
        'activity': proposal.activity.id,
        'day': proposal.slot.day.toIso(),
        'title': proposal.slot.title,
        'part': proposal.part.name,
        'swap_with': proposal.swapWith?.toIso(),
        'other': proposal.other?.title,
        'share': proposal.share,
      },
  ];
}

/// A case of `lighter`: the sets an accepted proposal takes out of a
/// program day; `null` when it changes nothing any more.
List<Json>? lighterOf(Json shared, Json json) {
  final lighter = lighterFor(
    sharedItem(json['activity']! as Json),
    CalendarDay.parse(json['day']! as String),
  );
  if (lighter == null) return null;
  final program = _progress(shared['program']! as Json, const []);
  final removals = lighterRemovals(
    program.plan(1, json['program_day']! as String),
    exercisesOf(shared),
    lighter,
  );
  return [
    for (final MapEntry(key: slot, value: cut) in removals.entries)
      {'slot': slot, 'exercise': cut.exerciseId, 'removed': cut.removed},
  ];
}
