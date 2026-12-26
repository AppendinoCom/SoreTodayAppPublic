import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';
import 'package:soretoday/domain/stats/records.dart';
import 'package:soretoday/domain/workout_sheet/workout_summary.dart';

import '../../support/workout_builders.dart';

void main() {
  final before = recordsOf(
    sessionsOf('run', [
      workoutOn(DateTime(2026, 3, 2), {
        'run': [cardioSet(1600, 5100)],
      }),
    ]),
    byDistance: true,
  );

  WorkoutSummary summaryOf(int seconds, num meters) => WorkoutSummary.of(
    workoutOn(DateTime(2026, 3, 9), {
      'run': [cardioSet(seconds, meters)],
    }),
    now: DateTime(2026, 3, 9, 13),
    distanceIds: const {'run'},
    cardioBefore: {'run': before},
  );

  test('a faster run is a record of the workout', () {
    final summary = summaryOf(1530, 5200);
    expect(summary.recordExerciseIds, ['run']);
    expect((summary.cardio.seconds, summary.cardio.meters), (1530, 5200));
    expect(summary.volume, 0);
  });

  test('a shorter, slower run is none', () {
    expect(summaryOf(1500, 4000).recordExerciseIds, isEmpty);
  });
}
