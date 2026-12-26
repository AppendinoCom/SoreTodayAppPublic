import 'dart:io';

import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_conditioning.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/generator/adapted_day.dart';
import 'package:soretoday/domain/generator/ahead_plan.dart';
import 'package:soretoday/domain/generator/conditioning.dart';
import 'package:soretoday/domain/generator/load_advice.dart';
import 'package:soretoday/domain/generator/session_target.dart';
import 'package:soretoday/domain/generator/smart_generator.dart';
import 'package:soretoday/domain/generator/smart_readiness.dart';
import 'package:soretoday/domain/generator/smart_workout.dart';
import 'package:soretoday/domain/generator/today_fatigue.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/load_grid.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/profile/exercise_preference.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/today/today_training.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../domain/cardio/shared_cases.dart';
import 'shared_week.dart';

/// Working out the cases of `fixtures/smart-workout.json`: a proposal of
/// the Smart workout from a profile, a log, a gym and the plans ahead.

final _library = {
  for (final entry in withCardioEntries(
    decodeExerciseLibrary(
      File('assets/library/exercises.json').readAsStringSync(),
    ),
  ).entries)
    entry.toExercise().id: entry.toExercise(),
};

Exercise _own(Json json) => Exercise(
  id: json['id']! as String,
  name: json['name']! as String,
  primaryMuscles: (json['muscles']! as List<Object?>).cast(),
  equipment: (json['equipment']! as List<Object?>).cast(),
  isArchived: json['archived'] == true,
);

Map<String, Exercise> _exercisesOf(Json shared) => {
  ..._library,
  for (final own in casesOf(shared, 'own')) own['id']! as String: _own(own),
};

Gym? _gymOf(Json shared, Object? id) =>
    id == null ? null : Gym.fromJson((shared['gyms']! as Json)[id]! as Json);

DateTime _at(Object? local) => DateTime.parse(local! as String);

/// Sets of a log, numbered within their kind; `x` is how many alike.
List<LoggedSet> _sets(List<Object?> sets, DateTime at) {
  final next = <SetType, int>{};
  return [
    for (final set in sets.cast<Json>())
      for (var i = 0; i < (set['x'] as int? ?? 1); i++)
        () {
          final type = SetType.values.byName(
            set['type'] as String? ?? 'working',
          );
          final index = next.update(type, (n) => n + 1, ifAbsent: () => 0);
          return LoggedSet(
            type: type,
            index: index,
            loggedAt: at,
            weight: set['weight'] as num?,
            weightText: set['text'] as String?,
            reps: set['reps'] as int?,
            seconds: set['seconds'] as int?,
            meters: set['meters'] as num?,
            rir: set['rir'] as num?,
            cardio: CardioMetrics.fromJson(set['cardio']),
          );
        }(),
  ];
}

List<Workout> _logOf(Json shared, Object? name) => [
  for (final (index, json) in casesOf(
    shared['logs']! as Json,
    name! as String,
  ).indexed)
    Workout(
      id: 'w${index + 1}',
      startedAt: _at(json['at']),
      completedAt: json['open'] == true
          ? null
          : _at(json['at']).add(const Duration(hours: 1)),
      readiness: json['lighter'] == true
          ? const WorkoutReadiness(level: ReadinessEase.lighter)
          : null,
      exercises: [
        for (final MapEntry(key: id, :value)
            in (json['exercises']! as Json).entries)
          WorkoutExercise(
            exerciseId: id,
            sets: _sets(value! as List<Object?>, _at(json['at'])),
          ),
      ],
    ),
];

SessionChoice _choiceOf(Object? json) => switch (json) {
  {'focus': final String focus} => SplitSession(
    WorkoutFocus.values.byName(focus),
  ),
  {'muscles': final List<Object?> muscles} => MuscleSession(muscles.cast()),
  _ => const AutoSession(),
};

/// What a case asks for, and what its edits need again.
class SharedSmart {
  SharedSmart(Json shared, this.json)
    : exercises = _exercisesOf(shared),
      gym = _gymOf(shared, json['gym']),
      log = _logOf(shared, json['log']),
      now = _at(json['now'] ?? shared['now']);

  final Json json;
  final Map<String, Exercise> exercises;
  final Gym? gym;
  final List<Workout> log;
  final DateTime now;

  late final TrainingProfile profile = TrainingProfile.fromJson(
    json['profile'],
  );
  late final AppPrefs prefs = AppPrefs(
    weightUnit: WeightUnit.values.byName(json['unit'] as String? ?? 'kg'),
  );
  late final List<CardioActivity> cardio = cardioActivities(log, exercises);
  late final RecoveryState recovery = _recovery();
  late final CardioConditioning coach = () {
    final own = CardioPrefs.fromJson(json['cardio'], goal: profile.goal);
    return CardioConditioning(
      efforts: [for (final activity in cardio) ...activity.efforts],
      skipped: own.skipped,
      now: now,
      prefs: own,
      minutesLeft: json['minutes_left'] as int?,
      plannedMinutes: json['planned_minutes'] as int?,
    );
  }();
  late final TodayTraining _training = todayTraining(
    now: now,
    workouts: log,
    exercises: exercises,
    cardio: cardio,
  );

  RecoveryState _recovery() {
    final real = recoveryOf(log, exercises: exercises, now: now);
    return json['again_today'] == true
        ? sparedToday(real, _training.trainedMuscles)
        : real;
  }

  double get barWeight => platesAt(gym, prefs.plates).barWeight.toDouble();

  AheadAdjustment get ahead {
    final plans = [
      for (final plan in json['plans'] as List<Object?>? ?? const [])
        sharedItem({'sort_order': 0, ...plan! as Json}),
    ];
    final day = CalendarDay.of(now);
    final near = [
      for (final plan in plans)
        if (day.daysUntil(plan.day) case final d when d >= 1 && d <= aheadDays)
          plan,
    ];
    final ahead = withToday(aheadOf(near, day), _training);
    final taper = taperFor(plans, day);
    return taper == null ? ahead : ahead.tapered(taper.race, taper.share);
  }

  ReadinessAdjustment get readiness => switch (json['readiness']) {
    final Json json => ReadinessAdjustment(
      level: ReadinessEase.values.byName(json['level']! as String),
      band: switch (json['band']) {
        final String band => ReadinessBand.values.byName(band),
        _ => null,
      },
      score: json['score'] as int?,
    ),
    _ => ReadinessAdjustment.none,
  };

  SmartWorkout get proposal => generateSmartWorkout(
    SmartRequest(
      exercises: exercises,
      workouts: log,
      now: now,
      minutes: json['minutes']! as int,
      profile: profile,
      preferences: ExercisePreferences({
        for (final MapEntry(:key, :value)
            in (json['marks'] as Json? ?? const {}).entries)
          key: ExercisePreference.values.byName(value! as String),
      }),
      choice: _choiceOf(json['choice']),
      gym: gym,
      recovery: recovery,
      seed: json['seed']! as int,
      grid: loadGridFor(gym, prefs),
      barWeight: barWeight,
      conditioning: coach,
      ahead: ahead,
      readiness: readiness,
    ),
  );

  LoadAdvisor get _advisor => LoadAdvisor(
    workouts: log,
    exercises: exercises,
    now: now,
    level: profile.level,
    grid: loadGridFor(gym, prefs),
    barWeight: barWeight,
  );

  SmartWorkout edited(SmartWorkout workout, Json edit) => switch (edit) {
    {'remove': final int index} => workout.without(index),
    {'move': final int from, 'to': final int to} => workout.moved(from, to),
    {'sets': final int count, 'of': final int index} => workout.withWorkingSets(
      index,
      count,
    ),
    {'replace': final int index, 'with': final String id} => workout.replaced(
      index,
      exercises[id]!,
      advisor: _advisor,
    ),
    {'add': final String id} => workout.added(
      exercises[id]!,
      advisor: _advisor,
    ),
    {'cardio': final String choice} => workout.withConditioning(
      coach.plan(
        ConditioningRequest(
          profile: profile,
          sessionMinutes: json['minutes']! as int,
          gym: gym,
          recovery: recovery,
          choice: CardioBlockChoice.values.byName(choice),
        ),
      ),
    ),
    _ => throw ArgumentError.value(edit),
  };
}

double _rounded(double value) => double.parse(value.toStringAsFixed(6));

String? _local(DateTime? at) => at?.toIso8601String().substring(0, 19);

Json? _load(LoadSuggestion? load) => load == null
    ? null
    : {
        'kilograms': _rounded(load.kilograms),
        'source': load.source.name,
        'held': load.held,
      };

Json? _block(ConditioningBlock? block) => block == null
    ? null
    : {
        'minutes': block.minutes,
        'placement': block.placement.name,
        'slot': block.slot?.toJson(),
      };

Json _ahead(AheadAdjustment ahead) => {
  'legs': _rounded(ahead.legs),
  'upper': _rounded(ahead.upper),
  'cardio': ahead.cardio?.name,
  'harder': ahead.harder,
  'because': ahead.because?.id,
  'spared': ahead.spared?.name,
  'today': ahead.today?.workoutId,
  'taper': ahead.taper,
  'race': ahead.race?.id,
};

/// The whole proposal of a case after its edits, and what it starts as.
Json smartWorkoutOf(Json shared, Json json) {
  final smart = SharedSmart(shared, json);
  var workout = smart.proposal;
  for (final edit in json['edits'] as List<Object?>? ?? const []) {
    workout = smart.edited(workout, edit! as Json);
  }
  final start = smartStartOf(
    workout.planToStart(
      'Smart',
      noteOf: (pick) => switch (pick.load?.source) {
        null || LoadSource.progression => null,
        final source => source.name,
      },
    ),
    workout.readiness,
  );
  return {
    'focus': workout.target.focus?.name,
    'muscles': [
      for (final target in workout.target.targets)
        {
          'muscle': target.muscle,
          'freshness': _rounded(target.freshness),
          'weekly_sets': target.weeklySets,
          'weekly_target': target.weeklyTarget,
          'last_trained_at': _local(target.lastTrainedAt),
        },
    ],
    'lifts': [
      for (final (index, pick) in workout.picks.indexed)
        {
          'slot': workout.routine.slots[index].toJson(),
          'muscle': pick.muscle,
          'load': _load(pick.load),
          'cut': workout.cutAt(index),
        },
    ],
    'conditioning': _block(workout.conditioning),
    'ahead': _ahead(workout.ahead),
    'minutes': workout.estimatedMinutes,
    'uncut_minutes': workout.uncutEstimatedMinutes,
    'starts': {
      'order': [for (final slot in start.plan.slots) slot.id],
      'sets': [for (final slot in start.plan.slots) workingSetsOf(slot)],
      'notes': [for (final slot in start.plan.slots) slot.note],
      'progression': start.plan.toJson()['progression'],
      'removed': start.removed,
      'mark': start.mark?.toJson(),
    },
  };
}

/// A proposal in one line a lift, for the many wishes of `sweep`.
List<String> smartLinesOf(Json shared, Json json) {
  final workout = SharedSmart(shared, json).proposal;
  return [
    for (final (index, pick) in workout.picks.indexed)
      [
        pick.exercise.id,
        pick.muscle,
        '${workingSetsOf(workout.routine.slots[index])} sets',
        if (workout.routine.slots[index].supersetGroup case final group?)
          'superset $group',
        if (pick.load case final load?)
          '${load.kilograms.toStringAsFixed(2)} kg ${load.source.name}',
      ].join(', '),
    if (workout.conditioning case final block?)
      '${block.exerciseId}, ${block.placement.name} ${block.minutes} min',
    '${workout.target.focus?.name}, ${workout.estimatedMinutes} min',
  ];
}

/// A case of `adapted`: a program day at a gym that cannot do all of it.
Json adaptedDayOf(Json shared, Json json) {
  final exercises = _exercisesOf(shared);
  final day = adaptDayToGym(
    Routine.fromJson({'id': 'd', 'name': 'Day', 'slots': json['slots']}),
    exercises,
    _gymOf(shared, json['gym'])!,
    trained: (json['trained']! as List<Object?>).cast<String>().toSet(),
    excluded: (json['never']! as List<Object?>).cast<String>().toSet(),
  );
  return {
    'swaps': [
      for (final swap in day.swaps)
        {
          'slot': swap.slotId,
          'from': swap.original.id,
          'to': swap.replacement?.id,
        },
    ],
    'slots': [for (final slot in day.routine.slots) slot.toJson()],
  };
}
