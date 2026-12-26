import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/watch/watch_app_opener.dart';
import 'package:soretoday/domain/watch/watch_cardio.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/watch/watch_view.dart';

final _start = DateTime.utc(2026, 12, 9, 17);

WatchWorkout _workout({
  String id = 'w1',
  bool logged = false,
  bool skipped = false,
  bool completed = false,
  bool finished = false,
  WatchCardio? cardio,
}) => WatchWorkout(
  id: id,
  isFinished: finished,
  name: 'Push A',
  startedAt: _start,
  unit: const WatchUnit(name: 'kg', perKg: 1),
  exercises: [
    WatchExercise(
      key: 'a',
      name: 'Press',
      isSkipped: skipped,
      isCompleted: completed,
      cardio: cardio,
      sets: [
        WatchSet(
          type: SetType.warmup,
          index: 0,
          kind: WatchSetKind.weight,
          suggested: const WatchSetValues(weight: 20, reps: 8),
          logged: logged ? const WatchSetValues(weight: 20, reps: 8) : null,
        ),
      ],
    ),
  ],
);

void main() {
  group('work in a workout', () {
    test('an untouched workout has none', () {
      expect(_workout().hasWork, isFalse);
      expect(_workout().opensByItself, isFalse);
    });

    test('a logged set, a skip or a completed exercise is work', () {
      expect(_workout(logged: true).hasWork, isTrue);
      expect(_workout(skipped: true).hasWork, isTrue);
      expect(_workout(completed: true).hasWork, isTrue);
    });

    test('a workout that opens on cardio goes to the watch at once', () {
      const run = WatchCardio(
        modality: 'run',
        activity: 'running',
        location: 'outdoor',
      );
      expect(_workout(cardio: run).opensByItself, isTrue);
    });
  });

  group('going to the watch', () {
    test('an untouched workout goes while it is fresh', () {
      final soon = _start.add(const Duration(minutes: 4));
      final late = _start.add(WatchWorkout.freshStart);
      expect(_workout().goesToWatch(_start), isTrue);
      expect(_workout().goesToWatch(soon), isTrue);
      expect(_workout().goesToWatch(late), isFalse);
    });

    test('an old workout goes once it has work', () {
      final late = _start.add(const Duration(hours: 1));
      expect(_workout(logged: true).goesToWatch(late), isTrue);
    });
  });

  group('WatchAppOpener', () {
    final soon = _start.add(const Duration(seconds: 1));
    final later = _start.add(const Duration(minutes: 20));

    test('opens the watch as soon as Start is pressed, once', () {
      final opener = WatchAppOpener();
      expect(opener.opensFor(_workout(), now: soon), isTrue);
      expect(opener.opensFor(_workout(), now: soon), isFalse);
      expect(opener.opensFor(_workout(logged: true), now: later), isFalse);
    });

    test('an old untouched workout waits for the first set, then opens', () {
      final opener = WatchAppOpener();
      expect(opener.opensFor(_workout(), now: later), isFalse);
      expect(opener.opensFor(_workout(), now: later), isFalse);
      expect(opener.opensFor(_workout(logged: true), now: later), isTrue);
      expect(opener.opensFor(_workout(logged: true), now: later), isFalse);
    });

    test('a trained workout seen first late does not open the watch', () {
      final opener = WatchAppOpener();
      expect(opener.opensFor(_workout(logged: true), now: later), isFalse);
    });

    test('a workout the watch started is open there already', () {
      final opener = WatchAppOpener();
      expect(
        opener.opensFor(_workout(), now: soon, startedOnWatch: true),
        isFalse,
      );
      expect(opener.opensFor(_workout(logged: true), now: soon), isFalse);
    });

    test('nothing to open for no workout or a finished one', () {
      final opener = WatchAppOpener();
      expect(opener.opensFor(null, now: soon), isFalse);
      expect(opener.opensFor(_workout(finished: true), now: soon), isFalse);
    });
  });
}
