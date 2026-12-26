import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/history_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/cardio/cardio.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';

import '../../support/first_start.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../workout/workout_harness.dart';
import '../../support/under_bars.dart';

Exercise _library(String id, String name) => Exercise(
  id: 'lib.$id',
  name: name,
  primaryMuscles: const ['Cardio'],
  libraryId: id,
  inputMode: SetInputMode.distance,
  source: ExerciseSource.library,
);

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> pumpCardio(WidgetTester tester) async {
    // The library's entries, there already (the test reads no assets).
    await ExerciseRepository(db).saveAll([
      _library('0685', 'Run'),
      _library('cardio-swim', 'Swimming'),
      _library('cardio-other', 'Other Activity'),
    ]);
    await SettingsRepository(db).put(AppPrefs.keyTimerEnabled, false);
    await SettingsRepository(db).put(
      TrainingProfile.settingsKey,
      const TrainingProfile(goal: TrainingGoal.generalFitness).toJson(),
    );
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...skipFirstStart,
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => trainingNow),
          restSignalsProvider.overrideWithValue(FakeRestSignals()),
        ],
        child: const SoreTodayApp(),
      ),
    );
    await tester.pumpAndSettle();
    // Cardio is a quick start of the Workouts tab.
    await tapOn(tester, find.text('Workouts'));
    await tapOn(tester, find.byKey(const ValueKey('quick_cardio')));
    expect(find.byType(CardioScreen), findsOneWidget);
  }

  Future<void> openLogSheet(WidgetTester tester) async {
    final log = find.byKey(const Key('cardio_log'));
    await scrollClear(tester, log, 200);
    await tapOn(tester, log);
  }

  /// Picks the activity labelled [label] from the activity row's sheet.
  Future<void> pick(WidgetTester tester, String label) async {
    final row = find.byKey(const Key('cardio_log_activity'));
    await revealClear(tester, row);
    await tapOn(tester, row);
    await tapOn(tester, find.text(label).last);
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    final field = find.byKey(Key(key));
    await revealClear(tester, field);
    await tester.enterText(field, text);
    await tester.pump();
  }

  Future<void> save(WidgetTester tester) async {
    final button = find.byKey(const Key('cardio_log_save'));
    await revealClear(tester, button);
    await tapOn(tester, button);
  }

  Future<List<Workout>> saved() => HistoryRepository(db).workouts();

  testWidgets('a swim is logged with its pool, lengths and stroke, and no '
      'incline or level', (tester) async {
    await pumpCardio(tester);
    await openLogSheet(tester);
    await pick(tester, 'Swim');

    expect(find.byKey(const Key('cardio_log_distance')), findsOneWidget);
    expect(find.byKey(const Key('cardio_detail_poolLength')), findsOneWidget);
    expect(find.byKey(const Key('cardio_detail_laps')), findsOneWidget);
    expect(find.byKey(const Key('cardio_stroke')), findsOneWidget);
    expect(find.byKey(const Key('cardio_detail_incline')), findsNothing);
    expect(find.byKey(const Key('cardio_detail_level')), findsNothing);
    expect(find.text('Distance (m)'), findsOneWidget);

    await type(tester, 'cardio_log_time', '35');
    await type(tester, 'cardio_detail_poolLength', '25');
    await type(tester, 'cardio_detail_laps', '60');
    await tapOn(tester, find.byKey(const Key('cardio_stroke')));
    await tapOn(tester, find.text('Freestyle').last);
    await save(tester);

    expect(find.text('Swim logged'), findsOneWidget);
    final workout = (await saved()).single;
    expect(workout.name, 'Swim');
    expect(workout.completedAt, isNotNull);
    final set = workout.exercises.single.sets.single;
    expect(workout.exercises.single.exerciseId, 'lib.cardio-swim');
    expect(set.seconds, 35 * 60);
    expect(set.meters, 1500);
    expect(set.cardio?.stroke, SwimStroke.freestyle);
    expect(set.cardio?.poolLength, 25);
  });

  testWidgets('another activity is logged by name, time and effort only', (
    tester,
  ) async {
    await pumpCardio(tester);
    await openLogSheet(tester);
    await pick(tester, 'Other activity');

    expect(find.byKey(const Key('cardio_log_distance')), findsNothing);
    expect(find.byKey(const Key('cardio_detail_incline')), findsNothing);
    expect(find.byKey(const Key('cardio_detail_effort')), findsOneWidget);

    await type(tester, 'cardio_log_time', '90');
    await save(tester);
    expect(find.text('Name the activity.'), findsOneWidget);
    expect(await saved(), isEmpty);

    await type(tester, 'cardio_log_name', 'Tennis');
    await type(tester, 'cardio_detail_effort', '8');
    await save(tester);

    final workout = (await saved()).single;
    expect(workout.name, 'Tennis');
    final set = workout.exercises.single.sets.single;
    expect(workout.exercises.single.exerciseId, 'lib.cardio-other');
    expect(set.seconds, 5400);
    expect(set.meters, 0);
    expect(set.cardio?.effort, 8);

    // The week counts it.
    final week = find.byKey(const Key('cardio_week'));
    await scrollClear(tester, week, 200);
    expect(
      find.descendant(of: week, matching: find.textContaining('90 of')),
      findsOneWidget,
    );
  });
}
