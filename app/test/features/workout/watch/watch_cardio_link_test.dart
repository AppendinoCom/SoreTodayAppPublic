import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/watch/watch_channel.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_clock_sync.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/free_session.dart';
import 'package:soretoday/domain/cardio/session_goal.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/watch/watch_view.dart';
import 'package:soretoday/features/cardio/cardio.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';
import 'package:soretoday/features/workout/watch/watch_link.dart';
import 'package:soretoday/features/workout/watch/watch_state_provider.dart';

import '../../../support/test_database.dart';
import '../workout_harness.dart';

class _FakeChannel extends WatchChannel {
  _FakeChannel() : super(isSupported: false);

  final sent = <WatchState>[];
  final queued = <WatchEvent>[];
  final _arrived = StreamController<void>.broadcast();

  @override
  Stream<void> get eventsArrived => _arrived.stream;

  void deliver(List<WatchEvent> events) {
    queued.addAll(events);
    _arrived.add(null);
  }

  @override
  Future<void> sendState(WatchState state) async => sent.add(state);

  @override
  Future<List<WatchEvent>> takeEvents() async {
    final taken = [...queued];
    queued.clear();
    return taken;
  }

  @override
  Future<bool> startWatchApp() async => true;
}

final _t0 = WorkoutHarness.start;

/// The phone with a free treadmill session open, linked to a fake watch.
class _Phone {
  _Phone(this.db);

  final AppDatabase db;
  final channel = _FakeChannel();
  late final ProviderContainer container;
  DateTime now = _t0.add(const Duration(minutes: 1));

  /// The clock the last state sent the watch, `null` for none.
  Map<String, Object?>? get sentClock {
    final exercise = channel.sent.last.workout?.exercises.single;
    return exercise?.cardio?.toJson()['clock'] as Map<String, Object?>?;
  }

  Future<void> link() async {
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        restSignalsProvider.overrideWithValue(FakeRestSignals()),
        watchChannelProvider.overrideWithValue(channel),
      ],
    );
    addTearDown(container.dispose);
    container.listen(segmentClocksProvider, (_, _) {});
    await keepWatchCurrent(container);
    await settle();
  }

  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await pumpEventQueue();
    }
  }
}

Future<(AppDatabase, String)> _treadmill() async {
  final db = testDatabase();
  addTearDown(db.close);
  await ExerciseRepository(db).saveAll(const [
    Exercise(
      id: 'tm',
      name: 'Treadmill Run',
      primaryMuscles: ['Cardio'],
      libraryId: 'cardio-treadmill',
      inputMode: SetInputMode.distance,
      source: ExerciseSource.library,
    ),
  ]);
  final workout = await WorkoutRepository(db).start(
    plan: Routine(
      id: 'f1',
      name: 'Treadmill',
      slots: [
        cardioSlot(
          freeCardioSession(
            CardioModality.treadmill,
            const SessionGoal.time(1800),
          ),
          id: 'f1.tm',
          exerciseId: 'tm',
        ),
      ],
    ),
    at: _t0,
  );
  return (db, workout.id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  CardioControl control(
    String workoutId,
    String key,
    CardioAction action,
    int minutes,
  ) => CardioControl(
    id: 'c-$action-$minutes',
    at: _t0.add(Duration(minutes: minutes)),
    workoutId: workoutId,
    exerciseKey: key,
    action: action,
  );

  test('Start, pause and end on the watch drive the phone clock, and the '
      'state carries it back', () async {
    final (db, id) = await _treadmill();
    final phone = _Phone(db);
    await phone.link();
    expect(phone.sentClock, isNull, reason: 'not started anywhere yet');
    final key = phone.channel.sent.last.workout!.exercises.single.key;

    phone.channel.deliver([control(id, key, CardioAction.start, 2)]);
    await phone.settle();
    expect(phone.sentClock?['startedAt'], '2026-12-05T09:02:00.000Z');

    phone.channel.deliver([control(id, key, CardioAction.pause, 10)]);
    await phone.settle();
    expect(phone.sentClock?['pausedAt'], '2026-12-05T09:10:00.000Z');

    phone.channel.deliver([control(id, key, CardioAction.end, 12)]);
    await phone.settle();
    expect(phone.sentClock?['index'], 1, reason: 'ended');
    expect(phone.sentClock?['done'], [480]);
  });

  test('a session started on the phone reaches the watch in the state, and '
      'survives the phone app being ended', () async {
    final (db, id) = await _treadmill();
    final phone = _Phone(db);
    await phone.link();
    final key = phone.channel.sent.last.workout!.exercises.single.key;
    phone.container
        .read(segmentClocksProvider.notifier)
        .apply(
          '$id/$key',
          const [
            CardioSegment(
              target: CardioTarget(kind: SegmentKind.steady, effort: 5),
            ),
          ],
          CardioAction.start,
          phone.now,
        );
    await phone.settle();
    expect(phone.sentClock?['startedAt'], '2026-12-05T09:01:00.000Z');

    final again = _Phone(db);
    await again.link();
    expect(again.sentClock?['startedAt'], '2026-12-05T09:01:00.000Z');
  });
}
