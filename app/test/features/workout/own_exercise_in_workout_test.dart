import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/exercise_photo_providers.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/photo_picker.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/free_workout/free_plan.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/features/common/exercise_media/exercise_photo_image.dart';
import 'package:soretoday/features/workout/workout_controller.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../../support/photo_files.dart';
import '../../support/under_bars.dart';
import 'workout_harness.dart';

const _hold = Exercise(
  id: 'own.hold',
  name: 'Wall hold',
  isCustom: true,
  inputMode: SetInputMode.time,
);

/// *Custom exercise* in the swap sheet: the form every exercise of the
/// lifter's own is made in, and what the workout does with it.
void main() {
  const noTimer = {AppPrefs.keyTimerEnabled: false};
  late Directory temp;
  late Directory folder;
  late File shot;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('own_exercise_test');
    folder = Directory('${temp.path}/exercise_photos');
    shot = await File('${temp.path}/shot.png').writeAsBytes(onePixelPng);
  });
  tearDown(() => temp.delete(recursive: true));

  Future<WorkoutHarness> open(WidgetTester tester, {List<String>? free}) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: noTimer,
      free: free,
      seed: (_) => ExerciseRepository(h.db).saveCustom(_hold),
      overrides: [
        exercisePhotoFolderProvider.overrideWithValue(() async => folder),
        pickExercisePhotoProvider.overrideWithValue((source) async => shot),
      ],
    );
    return h;
  }

  Future<List<SlotChange>> changes(WorkoutHarness h) async =>
      (await ProgramRepository(h.db).activeRun())!.changes;

  Future<Exercise> made(WorkoutHarness h, String name) async =>
      (await ExerciseRepository(
        h.db,
      ).all()).values.singleWhere((exercise) => exercise.name == name);

  /// Opens the form from the swap sheet of [exercise] and names the new one.
  Future<void> startNew(WorkoutHarness h, String exercise, String name) async {
    await h.openMenuOf(exercise, 'Swap');
    await h.tap(find.byKey(const Key('alternatives_create')));
    expect(find.text('New exercise'), findsOneWidget);
    await h.tester.enterText(
      find
          .descendant(
            of: find.byType(BottomSheet).last,
            matching: find.byType(TextField),
          )
          .first,
      name,
    );
    await h.tester.pumpAndSettle();
  }

  Finder swap() => find.widgetWithText(FilledButton, 'Swap');

  testWidgets('it is made in the one form, with a photo, and takes the slot', (
    tester,
  ) async {
    final h = await open(tester);
    await startNew(h, 'Bench press', 'Ring dip');
    // It starts from what the exercise it replaces trains.
    expect(
      find.descendant(
        of: find.byKey(const Key('exercise_form_muscle')),
        matching: find.text('Chest'),
      ),
      findsOneWidget,
    );
    await h.tap(find.byKey(const Key('exercise_photo_add')));
    await tester.tap(find.byKey(const Key('photo_take')));
    await settleFiles(tester);
    await tester.tap(find.text('Save'));
    await settleFiles(tester);

    // Back in the swap sheet it is picked, its photo beside its name.
    final exercise = await made(h, 'Ring dip');
    final row = find.byKey(Key('alternative_${exercise.id}'));
    expect(
      find.descendant(of: row, matching: find.byType(ExercisePhotoImage)),
      findsOneWidget,
    );
    expect(await changes(h), isEmpty);
    await h.tap(find.text('From now on'));
    await tester.tap(swap());
    await settleFiles(tester);

    expect(find.text('Bench press'), findsNothing);
    // The sets are the slot's.
    expect(h.rowLabels, ['W1', '1', '2']);
    expect(
      find.descendant(
        of: h.card('Ring dip'),
        matching: find.byType(ExercisePhotoImage),
      ),
      findsWidgets,
    );
    expect(exercise.canEdit, isTrue);
    expect(exercise.primaryMuscles, ['Chest']);
    expect((await changes(h)).single.patch, {
      'exercise': exercise.id,
      'note': null,
    });
    expect(folder.listSync(), hasLength(1));
    // It can be changed from the workout, like any of the lifter's own.
    await h.openMenuOf('Ring dip', 'Edit exercise');
    await revealClear(tester, find.byKey(const Key('exercise_photo_preview')));
    expect(find.byKey(const Key('exercise_photo_preview')), findsOneWidget);
  });

  testWidgets('leaving the form leaves the workout as it was', (tester) async {
    final h = await open(tester);
    await startNew(h, 'Bench press', 'Ring dip');
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(swap()).onPressed, isNull);
    final exercises = await ExerciseRepository(h.db).all();
    expect(exercises.values.map((e) => e.name), isNot(contains('Ring dip')));
  });

  testWidgets('it starts measured like the exercise it replaces', (
    tester,
  ) async {
    final h = await open(tester);
    await startNew(h, 'Plank', 'Side plank');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await made(h, 'Side plank')).inputMode, SetInputMode.time);
  });

  group('one measured by time, for one of weight and reps,', () {
    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(WorkoutScreen)));

    ExerciseSheet sheetOf(WorkoutHarness h) =>
        containerOf(h.tester)
            .read(workoutProvider(h.workoutId))
            .requireValue
            .sheets
            .first;

    Future<void> swapTo(
      WorkoutHarness h,
      String exerciseId, {
      bool fromNowOn = false,
    }) async {
      await containerOf(h.tester)
          .read(workoutProvider(h.workoutId).notifier)
          .swapExercise(sheetOf(h), exerciseId, fromNowOn: fromNowOn);
      await h.tester.pumpAndSettle();
    }

    testWidgets('is logged by time in this workout, and the way back finds '
        'the plan', (tester) async {
      final h = await open(tester);
      await swapTo(h, _hold.id);
      expect(sheetOf(h).inputMode, SetInputMode.time);
      expect(sheetOf(h).lines.map((line) => line.planned?.reps), [
        null,
        null,
        null,
      ]);
      expect(await changes(h), isEmpty);

      await swapTo(h, 'press');
      expect(sheetOf(h).inputMode, SetInputMode.numeric);
      expect(sheetOf(h).lines.last.planned?.reps?.label, '8-10');
      expect((await h.workout()).slotPatches, isEmpty);
    });

    testWidgets('is logged by time from now on', (tester) async {
      final h = await open(tester);
      // Tried for today first: nothing of that is left over.
      await swapTo(h, _hold.id);
      await swapTo(h, _hold.id, fromNowOn: true);
      expect((await changes(h)).single.patch!['input'], 'time');
      expect((await h.workout()).slotPatches, isEmpty);
      expect(sheetOf(h).inputMode, SetInputMode.time);
      expect(sheetOf(h).isSwapped, isFalse);

      await swapTo(h, 'press', fromNowOn: true);
      expect((await changes(h)).last.patch, isNull);
      expect(sheetOf(h).inputMode, SetInputMode.numeric);
    });

    testWidgets('is logged by time in a free workout', (tester) async {
      final h = await open(tester, free: ['press']);
      await swapTo(h, _hold.id);
      final slot = freePlanOf(await h.workout()).slots.single;
      expect((slot.exerciseId, slot.inputMode), (_hold.id, SetInputMode.time));
      expect(slot.sets, hasLength(3));
    });

    testWidgets('is undone with its measure', (tester) async {
      final h = await open(tester);
      final controller = containerOf(tester)
          .read(workoutProvider(h.workoutId).notifier);
      final before = await controller.swapTaken(sheetOf(h), _hold.id);
      await tester.pumpAndSettle();
      expect(sheetOf(h).inputMode, SetInputMode.time);
      await controller.undoSwap(before);
      await tester.pumpAndSettle();
      expect(sheetOf(h).exerciseId, 'press');
      expect(sheetOf(h).inputMode, SetInputMode.numeric);
      expect((await h.workout()).slotPatches, isEmpty);
    });
  });
}
