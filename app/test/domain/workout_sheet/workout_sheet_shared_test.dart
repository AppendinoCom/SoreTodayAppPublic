import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/set_removal.dart';
import 'package:soretoday/domain/workout_sheet/sheet_progress.dart';

import '../../support/shared_sheets.dart';

/// The cases the API reads too (`fixtures/workout-sheet.json`).
void main() {
  final shared = sharedFixture('workout-sheet');
  final plan = sharedPlan(shared);

  group('a workout lined up against its plan', () {
    for (final c in casesOf(shared)) {
      test(c['name']! as String, () {
        final sheets = buildWorkoutSheets(
          plan: c['plan'] == null ? plan : sharedPlan(c),
          workout: sharedWorkout(
            c['rows']! as List<Object?>,
            order: (c['order'] as List<Object?>?)?.cast<String>(),
          ),
        );
        expect(sheetTexts(sheets), c['sheets']);
        final progress = WorkoutProgress.of(sheets);
        expect(
          [progress.doneSets, progress.totalSets],
          [c['done'], c['total']],
        );
        if (c['blocks'] case final blocks?) {
          final cardio = progress.cardio!;
          expect([cardio.blocksDone, cardio.blocks], blocks);
        }
      });
    }
  });

  group('taking a set out', () {
    for (final c in casesOf(shared, 'removals')) {
      test(c['name']! as String, () {
        final removal = removeSetAt(
          index: c['index']! as int,
          count: c['count']! as int,
          floor: c['floor']! as int,
          removed: (c['removed']! as List<Object?>).cast<int>(),
        );
        expect(removal.dropped, c['dropped']);
        expect(removal.removed, c['left']);
      });
    }
  });
}
