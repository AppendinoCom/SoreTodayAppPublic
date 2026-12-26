import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/rest_rules.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/domain/watch/watch_commands.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/watch/watch_rest.dart';

import 'watch_fixtures.dart';

void main() {
  final start = DateTime.utc(2026, 12, 9, 17, 5);

  RestTimer running({String? workoutId = 'w1', int seconds = 120}) =>
      RestTimer.start(
        RestPlan(seconds, RestKind.manual),
        now: start,
        workoutId: workoutId,
      );

  group('the rest the watch shows', () {
    test('is the running rest of the workout, by hand or after a set', () {
      final timer = running();
      final now = start.add(const Duration(seconds: 10));
      expect(
        watchRestEndOf(timer, workoutId: 'w1', now: now),
        start.add(const Duration(seconds: 120)),
      );
    });

    test('is none without a rest, for another workout or once over', () {
      final now = start.add(const Duration(seconds: 10));
      expect(watchRestEndOf(null, workoutId: 'w1', now: now), isNull);
      expect(watchRestEndOf(running(), workoutId: 'w2', now: now), isNull);
      expect(
        watchRestEndOf(running(workoutId: null), workoutId: 'w1', now: now),
        isNull,
      );
      final over = start.add(const Duration(seconds: 120));
      expect(watchRestEndOf(running(), workoutId: 'w1', now: over), isNull);
    });

    test('travels in whole milliseconds', () {
      final timer = RestTimer.start(
        const RestPlan(90, RestKind.manual),
        now: start.add(const Duration(microseconds: 1234567)),
        workoutId: 'w1',
      );
      final end = watchRestEndOf(timer, workoutId: 'w1', now: start)!;
      expect(end.microsecond, 0);
      expect(end.isUtc, isTrue);
    });
  });

  group('a rest changed on the watch', () {
    final now = start.add(const Duration(seconds: 20));

    WatchRestChange? change({
      RestTimer? timer,
      DateTime? at,
      DateTime? endsAt,
      String workoutId = 'w1',
    }) => watchRestChangeOf(
      running: timer,
      workoutId: workoutId,
      at: at ?? now,
      endsAt: endsAt,
      now: now,
    );

    test('Skip ends the phone\'s rest', () {
      expect(change(timer: running()), const SkipRest());
      // An end already behind is a Skip too.
      expect(change(timer: running(), endsAt: now), const SkipRest());
    });

    test('the Crown moves it by the difference', () {
      final timer = running();
      expect(
        change(
          timer: timer,
          endsAt: timer.endsAt.add(const Duration(seconds: 30)),
        ),
        const ShiftRest(30),
      );
      expect(
        change(
          timer: timer,
          endsAt: timer.endsAt.subtract(const Duration(seconds: 45)),
        ),
        const ShiftRest(-45),
      );
      expect(change(timer: timer, endsAt: timer.endsAt), isNull);
    });

    test('nothing without a rest, for another workout, for old news or a '
        'newer rest', () {
      expect(change(), isNull);
      expect(change(timer: running(), workoutId: 'w2'), isNull);
      expect(
        change(timer: running(), at: now.subtract(const Duration(minutes: 3))),
        isNull,
      );
      // The phone started this rest well after the watch's Skip: the next
      // set was logged meanwhile.
      expect(
        change(
          timer: running(),
          at: start.subtract(const Duration(seconds: 30)),
        ),
        isNull,
      );
      // A few seconds of clock difference still count as the same rest.
      expect(
        change(
          timer: running(),
          at: start.subtract(const Duration(seconds: 3)),
        ),
        const SkipRest(),
      );
    });
  });

  group('the restChanged event', () {
    test('goes out and comes back the same, with and without an end', () {
      final endsAt = start.add(const Duration(seconds: 150));
      final moved = RestChanged(
        id: 'r1',
        at: start,
        workoutId: 'w1',
        endsAt: endsAt,
      );
      expect(moved.toJson(), {
        'v': 1,
        'id': 'r1',
        'at': '2026-12-09T17:05:00.000Z',
        'kind': 'restChanged',
        'workoutId': 'w1',
        'endsAt': '2026-12-09T17:07:30.000Z',
      });
      final back = WatchEvent.fromJson(moved.toJson())! as RestChanged;
      expect(back.endsAt, endsAt);
      final skipped =
          WatchEvent.fromJson({
                'v': 1,
                'id': 'r2',
                'at': '2026-12-09T17:05:00.000Z',
                'kind': 'restChanged',
                'workoutId': 'w1',
              })!
              as RestChanged;
      expect(skipped.endsAt, isNull);
    });

    test('is a rest change for the open workout only', () {
      final event = RestChanged(id: 'r1', at: start, workoutId: 'w1');
      final command =
          commandOf(event, workoutId: 'w1', sheets: watchSheets())!
              as ChangeRestCommand;
      expect(command.at, start);
      expect(command.endsAt, isNull);
      expect(commandOf(event, workoutId: 'w2', sheets: watchSheets()), isNull);
      expect(
        commandOf(
          event,
          workoutId: 'w1',
          sheets: watchSheets(),
          finishedAt: start,
        ),
        isNull,
      );
    });
  });
}
