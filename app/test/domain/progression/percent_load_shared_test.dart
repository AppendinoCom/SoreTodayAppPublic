import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/progression/percent_load.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/tips/tip_history.dart';
import 'package:soretoday/domain/workout_sheet/sheet_tips.dart';

import '../../support/shared_sheets.dart';

final _now = DateTime.utc(2026, 12, 22, 18);

DateTime _daysAgo(Object? days) => _now.subtract(Duration(days: days! as int));

Map<String, Object?> _map(Object? json) => (json! as Map).cast();

Workout _workout(Map<String, Object?> session) {
  final at = _daysAgo(session['daysAgo']);
  return Workout(
    id: 'w${session['daysAgo']}',
    startedAt: at,
    completedAt: at,
    exercises: [
      WorkoutExercise(
        exerciseId: 'e',
        sets: [
          for (final (index, set)
              in (session['sets']! as List<Object?>).map(_map).indexed)
            LoggedSet(
              type: SetType.values.byName(set['type'] as String? ?? 'working'),
              index: index,
              loggedAt: at,
              weight: set['weight'] as num?,
              reps: set['reps'] as int?,
            ),
        ],
      ),
    ],
  );
}

PercentLoad? _loadOf(Map<String, Object?> c) {
  final about = _map(c['exercise']);
  final exercise = Exercise(
    id: 'e',
    name: about['name']! as String,
    equipment: (about['equipment']! as List<Object?>).cast(),
  );
  final gym = c['gym'] == null
      ? null
      : Gym.fromJson({'id': 'g', 'name': 'Gym', ..._map(c['gym'])});
  final prefs = AppPrefs.fromMap(_map(c['settings'] ?? <String, Object?>{}));
  return percentLoadOf(
    exercise,
    history: TrainingHistory(
      workouts: [for (final s in casesOf(c, 'sessions')) _workout(s)],
      resets: {if (c['resetDaysAgo'] case final days?) 'e': _daysAgo(days)},
    ).of('e'),
    grid: plannedGrid(exercise, gym, prefs),
    now: _now,
  );
}

/// The cases the API reads too (`fixtures/percent-load.json`).
void main() {
  final shared = sharedFixture('percent-load');

  group('what a percentage of the maximum comes to', () {
    for (final c in casesOf(shared)) {
      test(c['name']! as String, () {
        final load = _loadOf(c)
            ?.of(PercentTarget.tryParse(c['percent']! as String)!);
        final expected = c['load'] as List<Object?>?;
        expect(
          load == null ? null : [load.from, load.to],
          expected == null
              ? isNull
              : [for (final kg in expected) closeTo(kg! as num, 0.001)],
        );
      });
    }
  });

  group('how a percentage reads', () {
    for (final c in casesOf(shared, 'texts')) {
      test('${c['value']} is ${c['label'] ?? 'none'}', () {
        expect(PercentTarget.fromJson(c['value'])?.label, c['label']);
      });
    }
  });
}
