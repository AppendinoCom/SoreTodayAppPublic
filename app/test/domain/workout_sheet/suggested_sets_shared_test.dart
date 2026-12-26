import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/week_kinds.dart';
import 'package:soretoday/domain/tips/tip_history.dart';
import 'package:soretoday/domain/workout_sheet/previous_values.dart';

import '../../support/shared_sheets.dart';

const _program = Program(
  id: 'p',
  name: 'P',
  weeks: [
    ProgramWeek(),
    ProgramWeek(label: 'Deload'),
  ],
);

DateTime _day(Object? day) => DateTime.parse('${day! as String}T10:00:00Z');

LoggedSet _set(Map<String, Object?> json) => LoggedSet.fromJson({
  ...json,
  'at': _day(json['at']).toIso8601String(),
  if (json['edited'] != null)
    'modifiedAt': _day(json['edited']).toIso8601String(),
});

Workout _session(Map<String, Object?> json) => Workout(
  id: json['at']! as String,
  startedAt: _day(json['at']),
  position: ProgramPosition(
    programId: 'p',
    cycle: 1,
    weekNumber: json['week'] == 'deload' ? 2 : 1,
    dayId: 'd',
  ),
  exercises: [
    WorkoutExercise(
      exerciseId: 'bench',
      slotId: json['slot'] as String?,
      sets: [for (final set in casesOf(json, 'sets')) _set(set)],
    ),
  ],
);

/// The cases the API reads too (`fixtures/suggested-sets.json`).
void main() {
  group('the set an empty row suggests', () {
    for (final c in casesOf(sharedFixture('suggested-sets'))) {
      test(c['name']! as String, () {
        final history = TrainingHistory(
          workouts: [for (final s in casesOf(c, 'sessions')) _session(s)],
          resets: {if (c['reset'] != null) 'bench': _day(c['reset'])},
          weekKinds: WeekKinds.of(const [_program]),
        ).of('bench', slotId: c['slot'] as String?);
        final [type, index] = c['place']! as List<Object?>;
        final found = previousValueOf(
          history,
          SetType.values.byName(type! as String),
          index! as int,
          byText: c['byText'] == true,
        )?.toJson();
        final suggested = c['suggested'] as Map<String, Object?>?;
        expect(found == null, suggested == null);
        for (final MapEntry(:key, :value) in (suggested ?? const {}).entries) {
          expect(found![key], value, reason: key);
        }
      });
    }
  });
}
