import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/guided_result.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

import '../../support/shared_answers.dart';
import '../../support/shared_sheets.dart';

final _at = DateTime.utc(2026, 12, 10, 18);

LoggedSet _set(Map<String, Object?> json) {
  final zones = json['zones'] as List<Object?>?;
  return LoggedSet(
    type: SetType.values.byName(json['type']! as String),
    index: json['index']! as int,
    loggedAt: _at,
    cardio: zones == null ? null : CardioMetrics(zoneSeconds: zones.cast()),
  );
}

List<Map<String, Object?>> _objects(Object? json) =>
    (json! as List<Object?>).cast();

/// The cases the API reads too (`fixtures/guided-result.json`).
void main() {
  final shared = sharedFixture('guided-result');
  final plan = Routine(
    id: 'r',
    name: 'Run',
    slots: _objects(shared['slots']).map(Slot.fromJson).toList(),
  );
  testSharedCases('guided-result', shared, (json) {
    final result = guidedResultOf(
      Workout(
        id: 'w',
        startedAt: _at,
        plan: plan,
        exercises: [
          for (final done in _objects(json['exercises']))
            WorkoutExercise(
              exerciseId: done['exercise']! as String,
              slotId: done['slot'] as String?,
              sets: _objects(done['sets']).map(_set).toList(),
            ),
        ],
      ),
    );
    if (result == null) return null;
    return {
      'intent': result.intent.name,
      'inRange': result.range.inRange,
      'measured': result.range.measured,
    };
  });
}
