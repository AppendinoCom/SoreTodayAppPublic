import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/live_records.dart';
import 'package:soretoday/features/workout/live_records.dart';

LiveRecord _record(int index) => LiveRecord(
  exerciseId: 'curl',
  set: LoggedSet(
    type: SetType.working,
    index: index,
    loggedAt: DateTime(2026, 12, 21, 6),
    weight: 40,
    reps: 10,
  ),
);

Map<String, LiveRecord> _records(List<int> indexes) => {
  for (final index in indexes) 'curl|s|working|$index': _record(index),
};

void main() {
  test('the records a workout opened with are never told', () {
    final seen = SeenRecords();
    expect(seen.fresh(null), isEmpty);
    expect(seen.fresh(_records([0])), isEmpty);
    expect(seen.fresh(_records([0])), isEmpty);
  });

  test('a new record is told even when a sync reloads the records just '
      'before it', () {
    final seen = SeenRecords()..fresh(_records([]));
    // The set is logged and a sync renews the workout: for a moment the
    // records are not known.
    expect(seen.fresh(null), isEmpty);
    expect(seen.fresh(_records([0])).map((r) => r.set.index), [0]);
    expect(seen.fresh(null), isEmpty);
    expect(seen.fresh(_records([0])), isEmpty);
    expect(seen.fresh(_records([0, 1])).map((r) => r.set.index), [1]);
  });
}
