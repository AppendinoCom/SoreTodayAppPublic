import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_photo_providers.dart';
import 'package:soretoday/data/exercise_photo_repository.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/photo_picker.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/features/common/exercise_media/exercise_photo_image.dart';
import 'package:soretoday/features/exercises/exercise_list_widgets.dart';
import 'package:soretoday/features/exercises/exercise_move_header.dart';
import 'package:soretoday/features/exercises/exercise_photo_header.dart';

import '../../support/fake_motions.dart';
import '../../support/fitbod_app.dart';
import '../../support/photo_files.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../../support/workout_builders.dart';

/// The lifter's own exercise the app also has a movement for.
const _curl = Exercise(
  id: 'own.curl',
  name: 'Odd Curl',
  primaryMuscles: ['Biceps'],
  equipment: ['dumbbell'],
  source: ExerciseSource.own,
  libraryId: '0294',
);

void main() {
  late AppDatabase db;
  late Directory temp;
  late Directory folder;
  late File shot;
  late List<PhotoSource> asked;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    temp = await Directory.systemTemp.createTemp('exercise_photo_test');
    folder = Directory('${temp.path}/exercise_photos');
    shot = await File('${temp.path}/shot.png').writeAsBytes(onePixelPng);
    asked = [];
  });
  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester, {PickPhoto? pick}) =>
      pumpTrainingApp(
        tester,
        db,
        overrides: [
          withMotions(const {'0294'}),
          exercisePhotoFolderProvider.overrideWithValue(() async => folder),
          pickExercisePhotoProvider.overrideWithValue(
            pick ??
                (source) async {
                  asked.add(source);
                  return shot;
                },
          ),
        ],
      );

  Future<void> seedPhoto(WidgetTester tester, Exercise exercise) =>
      tester.runAsync(() async {
        await ExerciseRepository(db).saveCustom(exercise);
        await ExercisePhotoRepository(
          db,
          () async => folder,
        ).save(exercise.id, shot, addedAt: trainingNow);
      });

  int filesKept() => folder.existsSync() ? folder.listSync().length : 0;

  Future<void> tapInForm(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    await revealClear(tester, target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String source) async {
    await tester.tap(find.byKey(Key(source)));
    await settleFiles(tester);
  }

  testWidgets('a new exercise is saved with its photo, then without it', (
    tester,
  ) async {
    await pumpApp(tester);
    await openExercises(tester);
    await tester.tap(find.byTooltip('New exercise'));
    await tester.pumpAndSettle();
    final name = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(name.first, 'Tibia machine');
    await tapInForm(tester, 'exercise_photo_add');
    await choose(tester, 'photo_take');
    expect(asked, [PhotoSource.camera]);
    expect(find.byKey(const Key('exercise_photo_preview')), findsOneWidget);
    // Kept only with the exercise.
    expect(filesKept(), 0);

    await tester.tap(find.text('Save'));
    await settleFiles(tester);
    expect(filesKept(), 1);
    expect(find.byType(ExercisePhotoHeader), findsOneWidget);

    await tester.tap(find.byTooltip('Edit exercise'));
    await tester.pumpAndSettle();
    await tapInForm(tester, 'exercise_photo_change');
    await choose(tester, 'photo_pick');
    await tapInForm(tester, 'exercise_photo_remove');
    expect(find.byKey(const Key('exercise_photo_add')), findsOneWidget);
    await tester.tap(find.text('Save'));
    await settleFiles(tester);
    expect(filesKept(), 0);
    expect(find.byType(ExercisePhotoHeader), findsNothing);
    await closeApp(tester);
  });

  testWidgets('leaving the form changes no photo', (tester) async {
    await seedPhoto(tester, _curl);
    await pumpApp(tester);
    await settleFiles(tester);
    await openExercises(tester);
    await tester.tap(find.widgetWithText(ExerciseListRow, 'Odd Curl'));
    await settleFiles(tester);
    await tester.tap(find.byTooltip('Edit exercise'));
    await tester.pumpAndSettle();
    await tapInForm(tester, 'exercise_photo_remove');
    await tester.tapAt(const Offset(200, 30));
    await settleFiles(tester);

    expect(filesKept(), 1);
    expect(find.byType(ExercisePhotoHeader), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the photo stands before the movement, in the list and on the '
      'page, and a tap shows it whole', (tester) async {
    await seedPhoto(tester, _curl);
    await pumpApp(tester);
    await openExercises(tester);
    await settleFiles(tester);
    final row = find.widgetWithText(ExerciseListRow, 'Odd Curl');
    Finder inRow(Type type) =>
        find.descendant(of: row, matching: find.byType(type));
    expect(inRow(ExercisePhotoImage), findsOneWidget);
    expect(inRow(FakeStill), findsNothing);

    await tester.tap(row);
    await settleFiles(tester);
    expect(find.byType(ExercisePhotoHeader), findsOneWidget);
    expect(find.byType(ExerciseMoveHeader), findsNothing);
    await tester.tap(find.byKey(const Key('exercise_photo_header')));
    await settleFiles(tester);
    expect(
      find.byKey(const ValueKey('exercise_media_sheet_photo')),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('without its file the movement is back', (tester) async {
    await seedPhoto(tester, _curl);
    await tester.runAsync(() => folder.delete(recursive: true));
    await pumpApp(tester);
    await openExercises(tester);
    await settleFiles(tester);
    expect(
      find.descendant(
        of: find.widgetWithText(ExerciseListRow, 'Odd Curl'),
        matching: find.byType(FakeStill),
      ),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('a workout shows it, whole behind a tap', (tester) async {
    await seedPhoto(tester, _curl);
    await WorkoutRepository(db).saveAll([
      workoutOn(DateTime(2026, 12, 4), {
        _curl.id: [loggedSet(20, 10)],
      }, id: 'odd'),
    ]);
    await pumpApp(tester);
    await pushRoute(tester, workoutRoute('odd'));
    await settleFiles(tester);
    expect(find.byType(ExercisePhotoImage), findsWidgets);

    final button = find.byKey(const ValueKey('exercise_card_media'));
    if (button.evaluate().isEmpty) {
      await tester.tap(find.text('Odd Curl').first);
      await tester.pumpAndSettle();
    }
    await tester.tap(button);
    await settleFiles(tester);
    expect(
      find.byKey(const ValueKey('exercise_media_sheet_photo')),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('a deleted exercise takes its photo along', (tester) async {
    await seedPhoto(tester, _curl);
    await pumpApp(tester);
    await openExercises(tester);
    await tester.tap(find.widgetWithText(ExerciseListRow, 'Odd Curl'));
    await settleFiles(tester);
    await tester.tap(find.byTooltip('Delete exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await settleFiles(tester);
    expect(filesKept(), 0);
    await closeApp(tester);
  });

  testWidgets('a refused camera says so and changes nothing', (tester) async {
    await pumpApp(tester, pick: (source) => throw StateError('refused'));
    await openExercises(tester);
    await tester.tap(find.byTooltip('New exercise'));
    await tester.pumpAndSettle();
    await tapInForm(tester, 'exercise_photo_add');
    await tester.tap(find.byKey(const Key('photo_take')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Could not add the photo'), findsOneWidget);
    expect(find.byKey(const Key('exercise_photo_add')), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await closeApp(tester);
  });
}
