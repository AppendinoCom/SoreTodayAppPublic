import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/set_duplicate.dart';
import 'package:soretoday/domain/workout_sheet/set_entry.dart';

final _at = DateTime.utc(2026, 12, 11, 9);

void main() {
  test('a logged set copies its load and count, never its RIR', () {
    final line = SetLine(
      type: SetType.working,
      index: 1,
      logged: LoggedSet(
        type: SetType.working,
        index: 1,
        loggedAt: _at,
        weight: 62.5,
        reps: 8,
        rir: 2,
        restSecondsActual: 120,
      ),
    );
    final copy = duplicateValuesOf(
      line,
      typed: const SetEntry(weight: 1, reps: 1),
    )!;
    expect((copy.weight, copy.reps, copy.rir), (62.5, 8, null));
  });

  test('a set not logged copies what was typed, RIR left out', () {
    const line = SetLine(type: SetType.warmup, index: 0);
    final copy = duplicateValuesOf(
      line,
      typed: const SetEntry(weightText: 'Red band', seconds: 30, rir: 1),
    )!;
    expect((copy.weightText, copy.seconds, copy.rir), ('Red band', 30, null));
  });

  test('nothing entered or only RIR: nothing to copy', () {
    const line = SetLine(type: SetType.working, index: 0);
    expect(duplicateValuesOf(line), isNull);
    expect(duplicateValuesOf(line, typed: const SetEntry(rir: 2)), isNull);
  });
}
