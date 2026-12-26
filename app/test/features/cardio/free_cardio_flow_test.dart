import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/cardio/free_session.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/cardio/cardio.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';

import '../../support/first_start.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../workout/workout_harness.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late FakeRestSignals signals;

  setUp(() {
    db = testDatabase();
    now = trainingNow;
    signals = FakeRestSignals();
  });
  tearDown(() => db.close());

  Future<void> pumpCardioApp(WidgetTester tester) async {
    await ExerciseRepository(db).saveAll(const [
      Exercise(
        id: 'lib.0685',
        name: 'Run',
        primaryMuscles: ['Cardio'],
        libraryId: '0685',
        inputMode: SetInputMode.distance,
        source: ExerciseSource.library,
      ),
      Exercise(
        id: 'lib.cardio-treadmill',
        name: 'Treadmill Run',
        primaryMuscles: ['Cardio'],
        libraryId: 'cardio-treadmill',
        inputMode: SetInputMode.distance,
        source: ExerciseSource.library,
      ),
    ]);
    final settings = SettingsRepository(db);
    await settings.put(AppPrefs.keyTimerEnabled, false);
    await settings.put(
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
          restSignalsProvider.overrideWithValue(signals),
        ],
        child: const SoreTodayApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openChoice(WidgetTester tester) async {
    await tapOn(tester, find.text('Workouts'));
    await tapOn(tester, find.byKey(const ValueKey('quick_cardio')));
    expect(find.byType(CardioScreen), findsOneWidget);
    // The suggested session stays; the activities are tiles under it.
    expect(find.byKey(const Key('cardio_suggestion')), findsOneWidget);
    expect(find.byKey(const Key('cardio_activity_tiles')), findsOneWidget);
  }

  testWidgets('a run with a 10 minute goal signals at 10 minutes, goes on '
      'and logs the time it took', (tester) async {
    await pumpCardioApp(tester);
    await openChoice(tester);

    await tapOn(tester, find.byKey(const Key('cardio_choose_run')));
    await tapOn(tester, find.text('Set a goal'));
    await tapOn(tester, find.text('Time'));
    await tapOn(tester, find.text('10 min'));
    await tapOn(tester, find.byKey(const Key('cardio_goal_start')));

    expect(find.byKey(const Key('cardio_goal_live')), findsOneWidget);
    expect(find.text('Goal 10 min'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('cardio_timer_toggle')));
    await leaveLiveView(tester);

    now = now.add(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('5:00'), findsWidgets);
    expect(signals.beeps, isEmpty);

    now = now.add(const Duration(minutes: 5, seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Goal reached. Keep going or finish.'), findsOneWidget);
    expect(signals.beeps, [RestBeep.end]);
    expect(signals.vibrations, 1);
    expect(await db.select(db.loggedSets).get(), isEmpty);

    // Going on does not signal again.
    now = now.add(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(signals.beeps, hasLength(1));

    await tapOn(tester, find.byKey(const Key('cardio_timer_next')));
    final sets = await db.select(db.loggedSets).get();
    expect(sets.single.seconds, inInclusiveRange(720, 724));
    final workout = await db.select(db.workouts).getSingle();
    expect(workout.name, 'Run outside · 10 min');
    final plan = jsonDecode(workout.plan!) as Map<String, Object?>;
    final slot = (plan['slots']! as List).single as Map<String, Object?>;
    final set = (slot['sets']! as List).single as Map<String, Object?>;
    expect((set['cardio']! as Map)['goal'], {'kind': 'time', 'value': 600});

    // The goal is remembered for the next run.
    final stored = await SettingsRepository(db).all();
    expect(
      LastSessionGoals.fromJson(stored[LastSessionGoals.key]).goals,
      isNotEmpty,
    );
    await closeApp(tester);
  });

  testWidgets('a session with no goal shows the time so far until ended', (
    tester,
  ) async {
    await pumpCardioApp(tester);
    await openChoice(tester);

    await tapOn(tester, find.byKey(const Key('cardio_choose_treadmill')));
    // Just go is where a first start opens.
    expect(find.byKey(const Key('cardio_just_go_line')), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('cardio_goal_start')));

    expect(find.text('No goal: end when you like'), findsOneWidget);
    expect(find.byKey(const Key('cardio_goal_bar')), findsNothing);
    await tapOn(tester, find.byKey(const Key('cardio_timer_toggle')));
    await leaveLiveView(tester);
    now = now.add(const Duration(minutes: 90));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1:30:00'), findsOneWidget);
    expect(await db.select(db.loggedSets).get(), isEmpty);
    expect(signals.beeps, isEmpty);

    await tapOn(tester, find.byKey(const Key('cardio_timer_next')));
    final sets = await db.select(db.loggedSets).get();
    expect(sets.single.seconds, inInclusiveRange(5400, 5402));
    expect((await db.select(db.workouts).getSingle()).name, 'Treadmill');
    await closeApp(tester);
  });
}
