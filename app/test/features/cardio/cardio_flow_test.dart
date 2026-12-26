import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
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
import '../../support/workout_builders.dart';
import '../workout/workout_harness.dart';
import '../../support/under_bars.dart';

void main() {
  late AppDatabase db;
  late DateTime now;

  setUp(() {
    db = testDatabase();
    now = trainingNow;
  });
  tearDown(() => db.close());

  Future<void> pumpCardioApp(WidgetTester tester) async {
    // The run of the library, there already (the test reads no assets).
    await ExerciseRepository(db).saveAll(const [
      Exercise(
        id: 'lib.0685',
        name: 'Run',
        primaryMuscles: ['Cardio'],
        libraryId: '0685',
        inputMode: SetInputMode.distance,
        source: ExerciseSource.library,
      ),
    ]);
    await SettingsRepository(db).put(AppPrefs.keyTimerEnabled, false);
    // Cardio follows the training profile's goal; general fitness makes
    // the first session of the week a run outside.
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
          clockProvider.overrideWithValue(() => now),
          restSignalsProvider.overrideWithValue(FakeRestSignals()),
        ],
        child: const SoreTodayApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('from Workouts to a suggested session whose timer logs each '
      'segment as it ends', (tester) async {
    await pumpCardioApp(tester);

    // Cardio is a quick start of the Workouts tab.
    await tapOn(tester, find.text('Workouts'));
    await tapOn(tester, find.byKey(const ValueKey('quick_cardio')));
    expect(find.byType(CardioScreen), findsOneWidget);
    expect(find.byKey(const Key('cardio_suggestion')), findsOneWidget);
    final list = find
        .descendant(
          of: find.byType(CardioScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    // Below the suggestion: the activities as tiles, then the week.
    expect(find.byKey(const Key('cardio_activity_tiles')), findsOneWidget);
    await scrollClear(
      tester,
      find.byKey(const Key('cardio_week')),
      300,
      scrollable: list,
    );
    expect(find.byKey(const Key('cardio_week')), findsOneWidget);
    await scrollClear(
      tester,
      find.byKey(const Key('cardio_start')),
      -300,
      scrollable: list,
    );

    await tapOn(tester, find.byKey(const Key('cardio_start')));
    final panel = find.byKey(const Key('cardio_segment_panel'));
    expect(panel, findsOneWidget);
    expect(find.textContaining('Block 1 of'), findsOneWidget);
    expect(await db.select(db.loggedSets).get(), isEmpty);

    await tapOn(tester, find.byKey(const Key('cardio_timer_toggle')));
    await leaveLiveView(tester);
    // The warm-up is timed: once its time is up the timer moves on and
    // logs it with the time it took.
    now = now.add(const Duration(minutes: 11));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.textContaining('Block 2 of'), findsOneWidget);
    final sets = await db.select(db.loggedSets).get();
    expect(sets, hasLength(1));
    expect(sets.single.seconds, greaterThan(0));
    expect(sets.single.rir, isNull);

    await closeApp(tester);
  });

  testWidgets('cardio of the week shows on History, apart from muscle volume', (
    tester,
  ) async {
    // A 5 km run of 30 minutes on Thursday.
    await WorkoutRepository(db).saveAll([
      workoutOn(DateTime(2026, 12, 3), {
        'lib.0685': [
          LoggedSet(
            type: SetType.working,
            index: 0,
            loggedAt: DateTime(2026, 12, 3, 12, 30),
            seconds: 1800,
            meters: 5000,
          ),
        ],
      }, lasted: const Duration(minutes: 35)),
    ]);
    await pumpCardioApp(tester);
    await openProgressGroup(tester, 'cardio');
    final card = find.byKey(const Key('cardio_history_card'));
    await scrollClear(tester, card, 300);
    expect(
      find.descendant(of: card, matching: find.textContaining('30 min')),
      findsOneWidget,
    );
    await closeApp(tester);
  });
}
