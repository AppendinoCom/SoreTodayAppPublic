import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/watch/watch_commands.dart';
import 'package:soretoday/domain/watch/watch_event.dart';

import 'watch_fixtures.dart';

void main() {
  final at = DateTime.utc(2026, 12, 9, 18);

  test('Discard on the watch goes out and comes back the same', () {
    final event = WorkoutDiscarded(id: 'e1', at: at, workoutId: 'w1');
    expect(event.toJson(), {
      'v': 1,
      'id': 'e1',
      'at': '2026-12-09T18:00:00.000Z',
      'kind': 'workoutDiscarded',
      'workoutId': 'w1',
    });
    final back = WatchEvent.fromJson(event.toJson())! as WorkoutDiscarded;
    expect(back.workoutId, 'w1');
  });

  test('Discard throws away the open workout only, never a finished one', () {
    final event = WorkoutDiscarded(id: 'e1', at: at, workoutId: 'w1');
    expect(
      commandOf(event, workoutId: 'w1', sheets: watchSheets()),
      isA<DiscardWorkoutCommand>(),
    );
    expect(commandOf(event, workoutId: 'w2', sheets: watchSheets()), isNull);
    expect(
      commandOf(event, workoutId: 'w1', sheets: watchSheets(), finishedAt: at),
      isNull,
    );
  });
}
