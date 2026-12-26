import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/data_reset_service.dart';
import 'package:soretoday/data/history_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/watch/watch_view.dart';
import 'package:soretoday/features/workout/rest/rest_timer_controller.dart';
import 'package:soretoday/features/workout/workout_controller.dart';

import '../workout_harness.dart';

import 'watch_phone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sends the open workout, numbered', () async {
    final db = await seededWatchDatabase();
    final id = await startProgramDay(db);
    final phone = WatchPhone(db);
    await phone.link();
    expect(phone.last.workout?.id, id);
    expect(phone.last.revision, isNotNull);
    expect(phone.last.toJson()['rev'], phone.last.revision);
  });

  test('a finish says no workout and names the finished one', () async {
    final db = await seededWatchDatabase();
    final id = await startProgramDay(db);
    final phone = WatchPhone(db);
    await phone.link();
    await phone.controller(id).finish(at: phone.now);
    await phone.settle();
    expect(phone.last.workout, isNull);
    expect(phone.last.finishedId, id);
  });

  test('a discarded workout says no workout and is not finished', () async {
    final db = await seededWatchDatabase();
    final id = await startFreeWorkout(db, WorkoutHarness.start);
    final phone = WatchPhone(db);
    await phone.link();
    expect(phone.last.workout?.id, id);
    await phone.controller(id).discard();
    await phone.settle();
    expect(phone.last.workout, isNull);
    expect(phone.last.finishedId, isNull);
    expect(phone.last.toJson().containsKey('workout'), isTrue);
  });

  test('a deleted workout says no workout', () async {
    final db = await seededWatchDatabase();
    final id = await startProgramDay(db);
    final phone = WatchPhone(db);
    await phone.link();
    await HistoryRepository(db).deleteWorkout(id);
    await phone.settle();
    expect(phone.last.workout, isNull);
    expect(phone.last.finishedId, isNull);
  });

  test('wiping the data says no workout', () async {
    final db = await seededWatchDatabase();
    await startProgramDay(db);
    final phone = WatchPhone(db);
    await phone.link();
    await DataResetService(db).deleteHistory();
    await phone.settle();
    expect(phone.last.workout, isNull);
  });

  test('a workout started later replaces the open one', () async {
    final db = await seededWatchDatabase();
    await startProgramDay(db);
    final phone = WatchPhone(db);
    await phone.link();
    final cardio = await startFreeWorkout(
      db,
      WorkoutHarness.start.add(const Duration(minutes: 2)),
    );
    await phone.settle();
    expect(phone.last.workout?.id, cardio);
  });

  test('after a restart with nothing open the first state is idle', () async {
    final db = await seededWatchDatabase();
    final id = await startProgramDay(db);
    await WorkoutRepository(db).setCompleted(id, WorkoutHarness.start);
    final phone = WatchPhone(db);
    await phone.link();
    expect(phone.channel.sent, isNotEmpty);
    expect(phone.last.workout, isNull);
    expect(phone.last.finishedId, id);
  });

  test('a reset workout stays open and starts over', () async {
    final db = await seededWatchDatabase();
    final id = await startProgramDay(db);
    final phone = WatchPhone(db);
    await phone.link();
    final controller = phone.controller(id);
    final view = await phone.container.read(workoutProvider(id).future);
    final sheet = view.sheets.first;
    await controller.logSet(
      sheet,
      sheet.lines.first,
      const SetEntry(weight: 20, reps: 8),
    );
    await phone.settle();
    bool anyLogged(WatchState s) => s.workout!.exercises.any(
      (e) => e.sets.any((set) => set.logged != null),
    );
    expect(anyLogged(phone.last), isTrue);
    await controller.reset();
    await phone.settle();
    expect(phone.last.workout?.id, id);
    expect(anyLogged(phone.last), isFalse);
  });

  test('every state sent is numbered higher than the one before', () async {
    final db = await seededWatchDatabase();
    final id = await startFreeWorkout(db, WorkoutHarness.start);
    final phone = WatchPhone(db);
    await phone.link();
    await phone.controller(id).discard();
    await phone.settle();
    final revisions = [for (final s in phone.channel.sent) s.revision!];
    expect(revisions.length, greaterThan(1));
    for (var i = 1; i < revisions.length; i++) {
      expect(revisions[i], greaterThan(revisions[i - 1]));
    }
  });

  test('a phone app swiped away applies the watch\'s End when it is back, '
      'then says no workout', () async {
    final db = await seededWatchDatabase();
    final id = await startProgramDay(db);
    final phone = WatchPhone(db);
    final ended = WorkoutHarness.start.add(const Duration(minutes: 40));
    phone.channel.queued.add(
      WorkoutFinished(id: 'e1', at: ended, workoutId: id, healthSaved: true),
    );
    await phone.link();
    final workout = await phone.workouts.find(id);
    expect(workout?.completedAt, ended);
    expect(phone.last.workout, isNull);
    expect(phone.last.finishedId, id);
  });

  group('a set done on the watch', () {
    Future<(WatchPhone, String, ExerciseSheet)> open() async {
      final db = await seededWatchDatabase();
      final id = await startProgramDay(db);
      final phone = WatchPhone(db);
      await phone.link();
      // The workout screen is open on the phone.
      phone.controller(id);
      final view = await phone.container.read(workoutProvider(id).future);
      return (phone, id, view.sheets.first);
    }

    WatchEvent logged(String id, SetType type, int index, String event) =>
        SetLogged(
          id: event,
          at: WorkoutHarness.start.add(const Duration(minutes: 4)),
          workoutId: id,
          set: WatchSetRef(
            exerciseKey: 's.press/press',
            type: type,
            index: index,
          ),
          values: const WatchSetValues(weight: 60, reps: 8),
        );

    test('is stored and shown on the open workout screen', () async {
      final (phone, id, sheet) = await open();
      expect(sheet.key, 's.press/press');
      phone.channel.deliver([logged(id, SetType.warmup, 0, 'e1')]);
      await phone.settle();
      final stored = await phone.workouts.find(id);
      expect(stored!.exercises.first.sets.single.type, SetType.warmup);
      final shown = phone.container.read(workoutProvider(id)).value!;
      final line = shown.sheets.first.lines.firstWhere(
        (l) => l.type == SetType.warmup,
      );
      expect(line.logged?.weight, 60);
      expect(line.logged?.reps, 8);
    });

    test('a working set the plan asks RIR for is logged without it', () async {
      final (phone, id, _) = await open();
      phone.channel.deliver([
        logged(id, SetType.warmup, 0, 'e1'),
        logged(id, SetType.working, 0, 'e2'),
      ]);
      await phone.settle();
      final shown = phone.container.read(workoutProvider(id)).value!;
      final working = shown.sheets.first.lines.firstWhere(
        (l) => l.type == SetType.working && l.index == 0,
      );
      expect(working.planned?.rir, isNotNull);
      expect(working.logged?.reps, 8);
      expect(working.logged?.rir, isNull);
    });

    test('waiting while the app was away is applied when it is back', () async {
      final (phone, id, _) = await open();
      // Queued by the native side with no word to the engine.
      phone.channel.queued.add(logged(id, SetType.warmup, 0, 'e1'));
      final binding = TestWidgetsFlutterBinding.instance;
      void go(List<AppLifecycleState> states) {
        for (final state in states) {
          binding.handleAppLifecycleStateChanged(state);
        }
      }

      go(const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]);
      await phone.settle();
      expect(phone.channel.queued, isNotEmpty);
      go(const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      await phone.settle();
      final shown = phone.container.read(workoutProvider(id)).value!;
      final warmUp = shown.sheets.first.lines.firstWhere(
        (l) => l.type == SetType.warmup,
      );
      expect(warmUp.logged?.weight, 60);
    });
  });

  group('the watch app', () {
    test('is opened as soon as a workout starts on the phone, '
        'once', () async {
      final db = await seededWatchDatabase();
      final phone = WatchPhone(db);
      phone.now = WorkoutHarness.start.add(const Duration(seconds: 1));
      await phone.link();
      final id = await startProgramDay(db);
      await phone.settle();
      expect(phone.last.workout?.id, id);
      expect(phone.channel.watchAppStarts, 1, reason: 'no set logged yet');
      final view = await phone.container.read(workoutProvider(id).future);
      final sheet = view.sheets.first;
      await phone
          .controller(id)
          .logSet(
            sheet,
            sheet.lines.first,
            const SetEntry(weight: 20, reps: 8),
          );
      await phone.settle();
      expect(phone.channel.watchAppStarts, 1, reason: 'once per workout');
    });

    test('waits for the first set of an old workout found at launch', () async {
      final db = await seededWatchDatabase();
      final id = await startProgramDay(db);
      final phone = WatchPhone(db);
      phone.now = WorkoutHarness.start.add(const Duration(minutes: 9));
      await phone.link();
      expect(phone.last.workout?.id, id);
      expect(phone.channel.watchAppStarts, 0);
      final view = await phone.container.read(workoutProvider(id).future);
      final sheet = view.sheets.first;
      await phone
          .controller(id)
          .logSet(sheet, sheet.lines.first, const SetEntry(reps: 8));
      await phone.settle();
      expect(phone.channel.watchAppStarts, 1);
    });

    test('is not opened for a trained workout found at launch', () async {
      final db = await seededWatchDatabase();
      final id = await startProgramDay(db);
      final phone = WatchPhone(db);
      await phone.link();
      final view = await phone.container.read(workoutProvider(id).future);
      final sheet = view.sheets.first;
      await phone
          .controller(id)
          .logSet(sheet, sheet.lines.first, const SetEntry(reps: 8));
      await phone.settle();
      // Seen first with nothing done; the set makes it the watch's.
      expect(phone.channel.watchAppStarts, 1);
      final relaunched = WatchPhone(db)..now = phone.now;
      await relaunched.link();
      expect(relaunched.channel.watchAppStarts, 0);
    });
  });

  group('the rest', () {
    Future<(WatchPhone, String, ExerciseSheet)> open() async {
      final db = await seededWatchDatabase();
      final id = await startProgramDay(db);
      final phone = WatchPhone(db);
      await phone.link();
      final view = await phone.container.read(workoutProvider(id).future);
      return (phone, id, view.sheets.first);
    }

    RestTimerController rest(WatchPhone phone) =>
        phone.container.read(restTimerProvider.notifier);

    DateTime? restOf(WatchPhone phone) =>
        phone.container.read(restTimerProvider)?.timer.endsAt;

    // The bug: the watch kept showing the set after Rest on the phone,
    // because the state never said a rest was running.
    test('started with the Rest button reaches the watch, moved and '
        'skipped too', () async {
      final (phone, id, sheet) = await open();
      expect(phone.last.workout?.restEndsAt, isNull);
      phone.controller(id).startRest(sheet);
      await phone.settle();
      final endsAt = phone.last.workout?.restEndsAt;
      expect(endsAt, restOf(phone));
      expect(endsAt!.isAfter(phone.now), isTrue);
      expect(
        phone.last.toJson()['workout'],
        containsPair('restEndsAt', isA<String>()),
      );

      rest(phone).shift(15);
      await phone.settle();
      expect(
        phone.last.workout?.restEndsAt,
        endsAt.add(const Duration(seconds: 15)),
      );

      rest(phone).skip();
      await phone.settle();
      expect(phone.last.workout?.restEndsAt, isNull);
    });

    test('of a set logged on the phone reaches the watch', () async {
      final (phone, id, sheet) = await open();
      await phone
          .controller(id)
          .logSet(sheet, sheet.lines.first, const SetEntry(reps: 8));
      await phone.settle();
      expect(phone.last.workout?.restEndsAt, restOf(phone));
      expect(phone.last.workout?.restEndsAt, isNotNull);
    });

    test('Skip on the watch ends the phone\'s rest', () async {
      final (phone, id, sheet) = await open();
      phone.controller(id).startRest(sheet);
      await phone.settle();
      phone.channel.deliver([
        RestChanged(id: 'r1', at: phone.now, workoutId: id),
      ]);
      await phone.settle();
      expect(restOf(phone), isNull);
      expect(phone.last.workout?.restEndsAt, isNull);
    });

    test('the Crown on the watch moves the phone\'s rest', () async {
      final (phone, id, sheet) = await open();
      phone.controller(id).startRest(sheet);
      await phone.settle();
      final endsAt = restOf(phone)!;
      final later = endsAt.add(const Duration(seconds: 30));
      phone.channel.deliver([
        RestChanged(id: 'r1', at: phone.now, workoutId: id, endsAt: later),
      ]);
      await phone.settle();
      expect(restOf(phone), later);
      expect(phone.last.workout?.restEndsAt, later);
    });
  });

  group('the end of a workout on the watch', () {
    Future<(WatchPhone, String)> open({bool link = true}) async {
      final db = await seededWatchDatabase();
      final id = await startProgramDay(db);
      final phone = WatchPhone(db);
      if (link) await phone.link();
      return (phone, id);
    }

    final setAt = WorkoutHarness.start.add(const Duration(minutes: 3));
    final endAt = WorkoutHarness.start.add(const Duration(minutes: 4));

    WatchEvent set(String id, String event, {DateTime? at}) => SetLogged(
      id: event,
      at: at ?? setAt,
      workoutId: id,
      set: const WatchSetRef(
        exerciseKey: 's.press/press',
        type: SetType.warmup,
        index: 0,
      ),
      values: const WatchSetValues(weight: 60, reps: 8),
    );

    WatchEvent finish(String id, String event) =>
        WorkoutFinished(id: event, at: endAt, workoutId: id, healthSaved: true);

    test('waiting while the phone app was not running: its sets and the '
        'finish are applied in order when it opens', () async {
      final (phone, id) = await open(link: false);
      phone.channel.queued.addAll([set(id, 'e1'), finish(id, 'e2')]);
      await phone.link();
      final workout = await phone.workouts.find(id);
      expect(workout?.completedAt, endAt);
      expect(workout!.exercises.first.sets.single.reps, 8);
      expect(phone.last.workout, isNull);
      expect(phone.last.finishedId, id);
    });

    test('a second copy of the finish changes nothing', () async {
      final (phone, id) = await open();
      phone.channel.deliver([finish(id, 'e1')]);
      await phone.settle();
      phone.now = phone.now.add(const Duration(minutes: 10));
      phone.channel.deliver([finish(id, 'e1'), finish(id, 'e2')]);
      await phone.settle();
      expect((await phone.workouts.find(id))?.completedAt, endAt);
    });

    test('a set that comes after the finish is kept, without a rest', () async {
      final (phone, id) = await open();
      // The finish went over the mirrored session, the set it followed
      // only over WatchConnectivity, later.
      phone.channel.deliver([finish(id, 'e2')]);
      await phone.settle();
      phone.channel.deliver([set(id, 'e1')]);
      await phone.settle();
      final workout = await phone.workouts.find(id);
      expect(workout?.completedAt, endAt);
      expect(workout!.exercises.first.sets.single.reps, 8);
      expect(phone.container.read(restTimerProvider), isNull);
    });

    test(
      'finished on the phone meanwhile: the watch\'s finish is ignored',
      () async {
        final (phone, id) = await open();
        final onPhone = WorkoutHarness.start.add(const Duration(minutes: 2));
        await phone.controller(id).finish(at: onPhone);
        await phone.settle();
        phone.channel.deliver([finish(id, 'e1')]);
        await phone.settle();
        expect((await phone.workouts.find(id))?.completedAt, onPhone);
      },
    );

    test('Discard on the watch throws the workout away, also queued', () async {
      final (phone, id) = await open(link: false);
      phone.channel.queued.addAll([
        set(id, 'e1'),
        WorkoutDiscarded(id: 'e2', at: endAt, workoutId: id),
      ]);
      await phone.link();
      expect(await phone.workouts.find(id), isNull);
      expect(phone.last.workout, isNull);
      expect(phone.last.finishedId, isNot(id));
      // A late set of it goes nowhere.
      phone.channel.deliver([set(id, 'e3')]);
      await phone.settle();
      expect(await phone.workouts.find(id), isNull);
    });

    test('a late Discard never throws a finished workout away', () async {
      final (phone, id) = await open();
      phone.channel.deliver([
        finish(id, 'e1'),
        WorkoutDiscarded(id: 'e2', at: endAt, workoutId: id),
      ]);
      await phone.settle();
      expect((await phone.workouts.find(id))?.completedAt, endAt);
    });
  });
}
