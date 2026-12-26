import 'package:soretoday/domain/bands/band_load.dart';
import 'package:soretoday/domain/bands/band_role_of.dart';
import 'package:soretoday/domain/bands/band_scale.dart';
import 'package:soretoday/domain/bands/band_smart.dart';
import 'package:soretoday/domain/choices/choice_progress.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';

import 'shared_tips.dart' show Json, roundShared;

/// Answering the shared cases of the lists a load is picked from
/// (`fixtures/choice-progress.json`), which the API answers too.

final _start = DateTime.utc(2026, 12, 1, 9);

/// `Green x8@2` or `- x3`, a warm-up with `warmup ` before it.
LoggedSet _set(String text, int index, DateTime at) {
  final match = RegExp(r'^(warmup )?(.+?) x(\d+|-)(?:@([\d.]+))?$')
      .firstMatch(text)!;
  return LoggedSet(
    type: match[1] == null ? SetType.working : SetType.warmup,
    index: index,
    loggedAt: at,
    weightText: match[2] == '-' ? null : match[2],
    reps: match[3] == '-' ? null : int.parse(match[3]!),
    rir: match[4] == null ? null : num.parse(match[4]!),
  );
}

Exercise _exercise(String id, Object? json) => Exercise(
  id: id,
  name: (json! as Json)['name']! as String,
  equipment: ((json as Json)['equipment']! as List<Object?>).cast<String>(),
);

Json _choiceSet(ChoiceSet set) => {
  'label': set.label,
  'difficulty': set.difficulty,
  'reps': set.reps,
  'day': set.at.difference(_start).inDays,
};

/// What the app says about a shared case, written as the fixture has it.
Json sharedChoicesAnswer(Json json) {
  final exercise = _exercise('x', json['exercise']);
  final other = json['other'] == null ? null : _exercise('y', json['other']);
  final weights = GymWeights.fromJson(json['weights'] as Json? ?? const {});
  final slot = withGymBands(
    Routine(
      id: 'r',
      name: 'R',
      slots: [
        Slot.fromJson({'id': 's', 'exercise': 'x', ...json['slot']! as Json}),
      ],
    ),
    roleOf: (_) => defaultBandRoleOf(exercise),
    weights: weights,
  ).slots.single;
  final scale = slot.choiceScale;
  final workouts = [
    for (final (i, entry)
        in (json['sessions']! as List<Object?>).cast<Json>().indexed)
      Workout(
        id: 'w$i',
        startedAt: _start.add(Duration(days: entry['day']! as int)),
        exercises: [
          WorkoutExercise(
            exerciseId: entry['other'] == true ? 'y' : 'x',
            sets: [
              for (final (index, set)
                  in (entry['sets']! as List<Object?>).indexed)
                _set(
                  set! as String,
                  index,
                  _start.add(Duration(days: entry['day']! as int)),
                ),
            ],
          ),
        ],
      ),
  ];
  final sessions = sessionsOf('x', workouts);
  final records = choiceRecordsOf(sessions, scale);
  final planned = slot.sets.firstOrNull;
  final last = sessions.lastOrNull?.sets.firstOrNull;
  final tip = choiceTipOf(scale, planned: planned, previous: last);
  final bodyweight = (json['bodyweight'] as num?)?.toDouble();
  return {
    'easiestFirst': [for (final value in scale.easiestFirst) value.label],
    'progress': [
      for (final set in choiceProgressOf(sessions, scale)) _choiceSet(set),
    ],
    'hardest': records.hardest == null ? null : _choiceSet(records.hardest!),
    'mostReps': [for (final set in records.mostReps) _choiceSet(set)],
    'tip': tip == null
        ? null
        : {'value': tip.value.label, 'from': tip.from, 'reps': tip.reps},
    'start': startingBand(
      scale,
      workouts: workouts,
      exerciseId: 'x',
      planned: planned,
    ),
    'estimates': {
      for (final value in scale.values)
        value.label: scale.isGymBands
            ? roundShared(
                estimatedBandLoadKg(
                  role: scale.bandRole!,
                  label: value.label,
                  bands: weights.bandList,
                  bodyweightKg: bodyweight,
                ),
              )
            : null,
    },
    if (other != null) ...{
      'variant': assistedVariantOf(exercise, [exercise, other])?.id,
      'needsAssistance': needsAssistance(exercise, other, workouts),
    },
  };
}
