import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/watch/watch_channel.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/free_workout/free_plan.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/watch/watch_view.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';
import 'package:soretoday/features/workout/watch/watch_link.dart';
import 'package:soretoday/features/workout/watch/watch_state_provider.dart';
import 'package:soretoday/features/workout/workout_controller.dart';

import '../../../support/test_database.dart';
import '../workout_harness.dart';

/// Records the states the phone would send the watch.
class FakeWatchChannel extends WatchChannel {
  FakeWatchChannel() : super(isSupported: false);

  final sent = <WatchState>[];

  /// Events queued while the phone app was not running.
  final queued = <WatchEvent>[];

  final _arrived = StreamController<void>.broadcast();

  @override
  Stream<void> get eventsArrived => _arrived.stream;

  /// The watch sends [events] while the phone app runs.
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

  /// How often the phone opened the watch app.
  var watchAppStarts = 0;

  @override
  Future<bool> startWatchApp() async {
    watchAppStarts++;
    return true;
  }
}

/// The phone with one program day open, linked to a fake watch.
class WatchPhone {
  WatchPhone(this.db);

  final AppDatabase db;
  final channel = FakeWatchChannel();
  late final ProviderContainer container;
  DateTime now = WorkoutHarness.start.add(const Duration(minutes: 5));

  WorkoutRepository get workouts => WorkoutRepository(db);
  WatchState get last => channel.sent.last;

  Future<void> link({List<Override> overrides = const []}) async {
    container = ProviderContainer(
      overrides: [
        ...overrides,
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        restSignalsProvider.overrideWithValue(FakeRestSignals()),
        watchChannelProvider.overrideWithValue(channel),
      ],
    );
    addTearDown(container.dispose);
    await keepWatchCurrent(container);
    await settle();
  }

  /// Lets the database streams and providers catch up.
  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await pumpEventQueue();
    }
  }

  WorkoutController controller(String id) {
    container.listen(workoutProvider(id), (_, _) {});
    return container.read(workoutProvider(id).notifier);
  }
}

Future<AppDatabase> seededWatchDatabase() async {
  final db = testDatabase();
  addTearDown(db.close);
  await ExerciseRepository(db).saveAll(testProgram.exercises);
  final programs = ProgramRepository(db);
  await programs.save(testProgram);
  await programs.activate(testProgram.id, cycle: 1, at: WorkoutHarness.start);
  return db;
}

Future<String> startProgramDay(AppDatabase db) async =>
    (await WorkoutRepository(db).start(
      position: ProgramPosition(
        programId: testProgram.id,
        cycle: 1,
        weekNumber: 1,
        dayId: testProgram.days.first.id,
      ),
      at: WorkoutHarness.start,
    )).id;

Future<String> startFreeWorkout(AppDatabase db, DateTime at) async =>
    (await WorkoutRepository(db).start(
      plan: Routine(
        id: 'free',
        name: '',
        slots: [addedSlot(id: 'free.curl', exerciseId: 'curl')],
      ),
      at: at,
    )).id;
