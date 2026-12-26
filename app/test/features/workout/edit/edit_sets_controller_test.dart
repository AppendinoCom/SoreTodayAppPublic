import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/prefs_provider.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/slot_change_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/watch/watch_view.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/features/workout/workout_controller.dart';
import 'package:soretoday/features/workout/workout_slot_edits.dart';

import '../watch/watch_phone.dart';
import '../workout_harness.dart';

const _press = 's.press/press';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(WatchPhone, String)> programDay({
    Future<void> Function(AppDatabase db)? before,
  }) async {
    final db = await seededWatchDatabase();
    await before?.call(db);
    final id = await startProgramDay(db);
    final phone = WatchPhone(db);
    await phone.link();
    phone.controller(id);
    await phone.container.read(workoutProvider(id).future);
    await phone.settle();
    return (phone, id);
  }

  Future<WorkoutView> viewOf(WatchPhone phone, String id) =>
      phone.container.read(workoutProvider(id).future);

  Future<ExerciseSheet> sheetOf(
    WatchPhone phone,
    String id,
    String key,
  ) async => (await viewOf(phone, id)).sheetOf(key)!;

  WatchExercise watched(WatchPhone phone, String key) =>
      phone.last.workout!.exercises.firstWhere((e) => e.key == key);

  /// Bench press with myo-reps after its working sets.
  Future<void> addMyoReps(
    WatchPhone phone,
    String id, {
    bool lasting = false,
  }) async {
    final controller = phone.controller(id);
    final sheet = await sheetOf(phone, id, _press);
    final planned = controller.plannedSlotOf(sheet)!;
    await controller.editSlot(
      sheet,
      addIntensitySet(planned, SetType.myoRep),
      lasting: lasting,
    );
    await phone.settle();
  }

  Iterable<SetType> typesOf(Slot slot) => slot.sets.map((set) => set.type);

  group('in a workout of a program', () {
    test('a change for today goes into this workout only, and the watch '
        'follows it', () async {
      final (phone, id) = await programDay();
      expect(
        await phone
            .controller(id)
            .lastingReachOf(await sheetOf(phone, id, _press)),
        PlanEditReach.program,
      );

      await addMyoReps(phone, id);

      final workout = (await phone.workouts.find(id))!;
      expect(workout.slotPatches.keys, ['s.press']);
      final shown = (await sheetOf(phone, id, _press)).slot!;
      expect(typesOf(shown), contains(SetType.myoRep));
      expect(
        watched(phone, _press).sets.map((set) => set.type),
        contains(SetType.myoRep),
      );
      // The program is as it was.
      final run = await ProgramRepository(phone.db).activeRun();
      expect(run!.changes, isEmpty);
    });

    test('a lasting change goes into the run from this day on and keeps '
        'the lifter\'s earlier lasting change', () async {
      final (phone, id) = await programDay(
        before: (db) => SlotChangeRepository(db).add(
          'p',
          SlotChange(
            slotId: 's.press',
            cycle: 1,
            weekNumber: 1,
            dayId: 'd1',
            patch: const {'restNote': '90 s'},
            changedAt: WorkoutHarness.start.subtract(const Duration(days: 1)),
          ),
        ),
      );

      await addMyoReps(phone, id, lasting: true);

      final run = (await ProgramRepository(phone.db).activeRun())!;
      final later = resolveRunDay(
        run.program,
        run.changes,
        cycle: 1,
        weekNumber: 1,
        dayId: 'd1',
      ).slots.firstWhere((slot) => slot.id == 's.press');
      expect(typesOf(later), contains(SetType.myoRep));
      expect(later.restNote, '90 s');
      // The program's word stands; nothing is left for today alone.
      expect((await phone.workouts.find(id))!.slotPatches, isEmpty);
      expect(
        typesOf((await sheetOf(phone, id, _press)).slot!),
        contains(SetType.myoRep),
      );
    });

    test('a lasting change leaves a later week its own planned sets, '
        'laying the change over them', () async {
      final weekly = Program.fromJson({
        ...testProgram.toJson(),
        'weeks': [
          <String, Object?>{},
          {
            'patches': {
              's.press': {
                'sets': [
                  {'reps': '4-6', 'rir': 0, 'rest': 180},
                  {'reps': '4-6', 'rir': 0, 'rest': 180},
                  {'reps': '4-6', 'rir': 0, 'rest': 180},
                ],
              },
            },
          },
        ],
      });
      final (phone, id) = await programDay(
        before: (db) => ProgramRepository(db).save(weekly),
      );
      await addMyoReps(phone, id, lasting: true);

      final run = (await ProgramRepository(phone.db).activeRun())!;
      final week2 = resolveRunDay(
        run.program,
        run.changes,
        cycle: 1,
        weekNumber: 2,
        dayId: 'd1',
      ).slots.firstWhere((slot) => slot.id == 's.press');
      expect(week2.sets.map((set) => (set.type, set.reps?.label, set.rir)), [
        (SetType.warmup, null, null),
        for (var i = 0; i < 3; i++) (SetType.working, '4-6', 0),
        (SetType.myoRep, null, null),
      ]);
      expect(
        typesOf((await sheetOf(phone, id, _press)).slot!),
        contains(SetType.myoRep),
      );
      expect((await phone.workouts.find(id))!.slotPatches, isEmpty);
    });

    test('nothing changed is nothing to keep', () async {
      final (phone, id) = await programDay();
      final controller = phone.controller(id);
      final sheet = await sheetOf(phone, id, _press);
      await controller.editSlot(sheet, controller.plannedSlotOf(sheet)!);
      expect((await phone.workouts.find(id))!.slotPatches, isEmpty);
    });
  });

  group('in a free workout', () {
    Future<(WatchPhone, String)> freeWorkout({String? routineId}) async {
      final db = await seededWatchDatabase();
      final routine = Routine(
        id: 'r',
        name: 'Arms',
        slots: [
          Slot(
            id: 'free.curl',
            exerciseId: 'curl',
            sets: const [PlannedSet(), PlannedSet()],
          ),
        ],
      );
      await RoutineRepository(db).save(routine, at: WorkoutHarness.start);
      final id = (await WorkoutRepository(db).start(
        plan: routine,
        routineId: routineId,
        name: 'Arms',
        at: WorkoutHarness.start,
      )).id;
      final phone = WatchPhone(db);
      await phone.link();
      phone.controller(id);
      await phone.container.read(workoutProvider(id).future);
      await phone.settle();
      return (phone, id);
    }

    test('started from a routine, a lasting change goes into the routine '
        'too', () async {
      final (phone, id) = await freeWorkout(routineId: 'r');
      final controller = phone.controller(id);
      final sheet = await sheetOf(phone, id, 'free.curl/curl');
      expect(await controller.lastingReachOf(sheet), PlanEditReach.routine);
      await controller.editSlot(
        sheet,
        addWorkingSet(controller.plannedSlotOf(sheet)!),
        lasting: true,
      );
      await phone.settle();

      final routine = (await RoutineRepository(phone.db).find('r'))!;
      expect(routine.slots.single.sets, hasLength(3));
      final plan = (await phone.workouts.find(id))!.plan!;
      expect(plan.slots.single.sets, hasLength(3));
    });

    test('a change for today leaves the routine as it is', () async {
      final (phone, id) = await freeWorkout(routineId: 'r');
      final controller = phone.controller(id);
      final sheet = await sheetOf(phone, id, 'free.curl/curl');
      await controller.editSlot(
        sheet,
        addWorkingSet(controller.plannedSlotOf(sheet)!),
      );
      await phone.settle();
      final routine = (await RoutineRepository(phone.db).find('r'))!;
      expect(routine.slots.single.sets, hasLength(2));
      expect(
        (await phone.workouts.find(id))!.plan!.slots.single.sets,
        hasLength(3),
      );
    });

    test(
      'without a routine there is nowhere else for a change to go',
      () async {
        final (phone, id) = await freeWorkout();
        final sheet = await sheetOf(phone, id, 'free.curl/curl');
        expect(await phone.controller(id).lastingReachOf(sheet), isNull);
      },
    );
  });

  group('effort tracking', () {
    Future<void> trackEffort(WatchPhone phone, bool on) async {
      await phone.container
          .read(prefsProvider.notifier)
          .set(AppPrefs.keyTrackEffort, on);
      await phone.settle();
    }

    Future<void> settingOff(AppDatabase db) =>
        SettingsRepository(db).put(AppPrefs.keyTrackEffort, false);

    test('turned off, no set asks for RIR on the phone or the watch, and an '
        'edit keeps the targets in the plan', () async {
      final (phone, id) = await programDay(before: settingOff);
      final view = await viewOf(phone, id);
      expect(view.tracksEffort, isFalse);
      final sheet = view.sheetOf(_press)!;
      expect(sheet.slot!.sets.map((set) => set.rir), everyElement(isNull));
      expect(
        watched(phone, _press).sets.map((set) => set.rir),
        everyElement(isNull),
      );

      await addMyoReps(phone, id);
      final planned = phone.controller(id).plannedSlotOf(sheet)!;
      expect(
        planned.sets
            .where((set) => set.type == SetType.working)
            .map((set) => set.rir),
        [1, 0],
      );
    });

    test('turned off in the middle of a workout, it shows at once', () async {
      final (phone, id) = await programDay();
      expect(watched(phone, _press).sets.map((set) => set.rir), contains(1));
      await trackEffort(phone, false);
      expect((await viewOf(phone, id)).tracksEffort, isFalse);
      expect(
        watched(phone, _press).sets.map((set) => set.rir),
        everyElement(isNull),
      );
    });

    test('turned off after a set with RIR was logged, the watch gets no RIR '
        'at once, and RIR it still sends is not kept', () async {
      final (phone, id) = await programDay();
      SetLogged logged(String event, int index) => SetLogged(
        id: event,
        at: WorkoutHarness.start.add(Duration(minutes: 6 + index)),
        workoutId: id,
        set: WatchSetRef(
          exerciseKey: _press,
          type: SetType.working,
          index: index,
        ),
        values: const WatchSetValues(weight: 80, reps: 8, rir: 2),
      );
      phone.channel.deliver([logged('e1', 0)]);
      await phone.settle();
      WatchSet first() => watched(
        phone,
        _press,
      ).sets.firstWhere((set) => set.type == SetType.working && set.index == 0);
      expect(first().logged?.rir, 2);

      await trackEffort(phone, false);
      expect(first().logged?.rir, isNull);
      expect(
        watched(phone, _press).sets.map((set) => set.rir),
        everyElement(isNull),
      );

      phone.channel.deliver([logged('e2', 1)]);
      await phone.settle();
      final second = (await sheetOf(phone, id, _press)).lines.firstWhere(
        (line) => line.type == SetType.working && line.index == 1,
      );
      expect(second.logged?.reps, 8);
      expect(second.logged?.rir, isNull);
    });

    test('a program that tracks effort does so with the setting off', () async {
      final (phone, id) = await programDay(
        before: (db) async {
          await ProgramRepository(db)
              .save(testProgram.withEffort(EffortTracking.on));
          await settingOff(db);
        },
      );
      expect((await viewOf(phone, id)).tracksEffort, isTrue);
      expect(
        watched(phone, _press).sets.map((set) => set.rir),
        containsAll([1, 0]),
      );
    });

    test('a program that does not track effort shows none with the setting '
        'on', () async {
      final (phone, id) = await programDay(
        before: (db) =>
            ProgramRepository(db)
                .save(testProgram.withEffort(EffortTracking.off)),
      );
      expect((await viewOf(phone, id)).tracksEffort, isFalse);
      expect(
        watched(phone, _press).sets.map((set) => set.rir),
        everyElement(isNull),
      );
    });
  });
}
