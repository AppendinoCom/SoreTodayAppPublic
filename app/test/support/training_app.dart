import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/features/common/exercise_video.dart';

import 'under_bars.dart';
import 'workout_builders.dart';

export 'workouts_nav.dart' show openHistory, openProgressGroup;
import 'first_start.dart';

/// Saturday; the tests' "now".
final trainingNow = DateTime(2026, 12, 5, 9);

/// A small training history: a program with one day, four exercises and
/// three workouts, the second of which beats the first on the press.
Future<void> seedTraining(AppDatabase db) async {
  await ExerciseRepository(db).saveAll(const [
    Exercise(
      id: 'press',
      name: 'Bench Press',
      primaryMuscles: ['Chest'],
      videoUrl: 'https://youtu.be/dQw4w9WgXcQ',
      note: 'Pause on the chest.',
      substitutionIds: ['dip'],
    ),
    Exercise(id: 'dip', name: 'Dip', primaryMuscles: ['Chest']),
    Exercise(id: 'squat', name: 'Back Squat', primaryMuscles: ['Quads']),
    Exercise(id: 'curl', name: 'Cable Curl', primaryMuscles: ['Biceps']),
  ]);
  await ProgramRepository(db).save(
    const Program(
      id: 'p',
      name: 'Min-Max',
      days: [Routine(id: 'd1', name: 'Push')],
    ),
  );
  await WorkoutRepository(db).saveAll([
    workoutOn(
      DateTime(2026, 11, 23),
      {
        'press': [loggedSet(80, 8), loggedSet(80, 7)],
      },
      id: 'first',
      lasted: const Duration(minutes: 50),
      position: const ProgramPosition(
        programId: 'p',
        cycle: 1,
        weekNumber: 2,
        dayId: 'd1',
      ),
    ),
    workoutOn(
      DateTime(2026, 11, 30),
      {
        'press': [loggedSet(40, 10, type: SetType.warmup), loggedSet(85, 6)],
        'squat': [loggedSet(100, 5, rir: 1)],
      },
      id: 'second',
      lasted: const Duration(minutes: 65),
    ),
    workoutOn(DateTime(2026, 12, 3), {
      'curl': [loggedSet(12.5, 12)],
    }, id: 'third'),
  ]);
  await ExerciseRepository(db).saveNotes([
    ExerciseNote(
      exerciseId: 'press',
      text: 'Seat 4',
      createdAt: DateTime(2026, 11, 30, 12, 30),
    ),
  ]);
}

/// Starts the app on [db] with the clock at [trainingNow]; links opened
/// from it land in [openedLinks].
Future<void> pumpTrainingApp(
  WidgetTester tester,
  AppDatabase db, {
  List<Uri>? openedLinks,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...skipFirstStart,
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => trainingNow),
        openLinkProvider.overrideWithValue((link) async {
          openedLinks?.add(link);
          return true;
        }),
        ...overrides,
      ],
      child: const SoreTodayApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Goes to one of the five tabs by its label.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(FloatingTabBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens the exercise library, a row in Profile since the Wellness tab
/// took the Exercises tab's place.
Future<void> openExercises(WidgetTester tester) async {
  await openTab(tester, 'Profile');
  final row = find.byKey(const Key('settings_exercises'));
  await scrollClear(tester, row, 300, scrollable: find.byType(Scrollable).last);
  await tester.tap(row);
  await tester.pumpAndSettle();
}

/// Takes the app down, so that nothing of it is left running when the test
/// ends.
Future<void> closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 10));
}
