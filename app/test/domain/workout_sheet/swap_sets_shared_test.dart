import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/workout_sheet/exercise_swap.dart';

typedef _Json = Map<String, Object?>;

final _at = DateTime.utc(2026, 12, 25, 9);

List<_Json> _list(Object? json) => (json! as List<Object?>).cast<_Json>();

Map<SetType, List<int>> _removed(Object? json) => {
  for (final MapEntry(:key, :value) in (json as _Json? ?? const {}).entries)
    SetType.values.byName(key): (value! as List<Object?>).cast<int>(),
};

WorkoutExercise _exercise(_Json json) => WorkoutExercise(
  exerciseId: json['exercise']! as String,
  slotId: json['slot'] as String?,
  removedSets: _removed(json['removed']),
  sets: [
    for (final set in _list(json['sets']))
      LoggedSet(
        type: SetType.values.byName(set['type']! as String),
        index: set['index']! as int,
        loggedAt: _at,
        reps: 8,
      ),
  ],
);

/// The cases the API is held to as well (`fixtures/swap-sets.json`).
void main() {
  final shared = jsonDecode(
    File('../fixtures/swap-sets.json').readAsStringSync(),
  ) as _Json;

  group('the sets another exercise does not have to do', () {
    for (final c in _list(shared['cases'])) {
      test(c['name']! as String, () {
        final from = Slot.fromJson(c['slot']! as _Json);
        final to = applySlotPatch(from, swapExercisePatch(c['to']! as String));
        final workout = Workout(
          id: 'w',
          startedAt: _at,
          exercises: [
            for (final exercise in _list(c['exercises'])) _exercise(exercise),
          ],
        );
        expect(
          setsDoneBeforeSwap(workout, from: from, to: to),
          _removed(c['removed']),
        );
      });
    }
  });
}
