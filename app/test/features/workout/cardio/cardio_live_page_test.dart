import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/watch/watch_live.dart';
import 'package:soretoday/features/workout/cardio/cardio_live_page.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';
import 'package:soretoday/features/workout/watch/watch_live_view.dart';

import '../../../support/first_start.dart';
import '../../../support/free_app.dart';
import '../../../support/test_database.dart';
import '../../../support/training_app.dart';
import '../workout_harness.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late StreamController<WatchLive> watch;

  setUp(() {
    db = testDatabase();
    now = trainingNow;
    watch = StreamController<WatchLive>.broadcast();
  });
  tearDown(() async {
    await watch.close();
    await db.close();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await ExerciseRepository(db).saveAll(const [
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
          restSignalsProvider.overrideWithValue(FakeRestSignals()),
          watchLiveProvider.overrideWith((ref) => watch.stream),
        ],
        child: const SoreTodayApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  String? elapsed() =>
      (find.byKey(const Key('live_elapsed')).evaluate().single.widget as Text)
          .data;

  Future<void> startTreadmill(WidgetTester tester) async {
    await tapOn(tester, find.text('Workouts'));
    await tapOn(tester, find.byKey(const ValueKey('quick_cardio')));
    await tapOn(tester, find.byKey(const Key('cardio_choose_treadmill')));
    await tapOn(tester, find.text('Just go'));
    await tapOn(tester, find.byKey(const Key('cardio_goal_start')));
    await tapOn(tester, find.byKey(const Key('cardio_timer_toggle')));
  }

  testWidgets('Start opens the live view: heart rate, its zone, time in '
      'zone and average from the watch, the session time, pause and finish', (
    tester,
  ) async {
    await pumpApp(tester);
    await startTreadmill(tester);
    expect(find.byType(CardioLivePage), findsOneWidget);
    expect(find.text('Heart Rate'), findsOneWidget);
    // No zones of the lifter's own: estimated ones, and said so.
    expect(find.textContaining('estimated maximum'), findsOneWidget);

    final workout = await db.select(db.workouts).getSingle();
    final page = tester.widget<CardioLivePage>(find.byType(CardioLivePage));
    now = now.add(const Duration(minutes: 3));
    watch.add(
      WatchLive(
        workoutId: workout.id,
        exerciseKey: page.sheetKey,
        at: now,
        heartRate: 145,
        zoneSeconds: const [10, 40, 125, 0, 0],
        average: 138,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    // 145 bpm of an estimated 190 maximum is zone 3 (133–152).
    expect(find.text('145'), findsOneWidget);
    expect(find.text('ZONE 3'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('live_time_in_zone')),
        matching: find.text('2:05'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('live_average')),
        matching: find.text('138 BPM'),
      ),
      findsOneWidget,
    );
    expect(elapsed(), '3:00');

    await tester.tap(find.byKey(const Key('live_pause')));
    await tester.pump();
    now = now.add(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(elapsed(), '3:00', reason: 'paused time does not count');
    expect(find.text('PAUSED'), findsOneWidget, reason: 'said in the pill');

    await tester.tap(find.byKey(const Key('live_finish')));
    await tester.pumpAndSettle();
    expect(find.byType(CardioLivePage), findsNothing);
    // The session's card under it logs the ended session on its next tick.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    final sets = await db.select(db.loggedSets).get();
    expect(sets.single.seconds, 180);
    await closeApp(tester);
  });

  testWidgets('On a small phone with large text and no heart rate yet the '
      'page and its floating controls fit', (tester) async {
    await pumpApp(tester);
    await startTreadmill(tester);
    // iPhone 13 mini, text at 160 %.
    tester.view.physicalSize = const Size(1125, 2436);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(tester.takeException(), isNull);
    final heart =
        find.byKey(const Key('live_heart_rate')).evaluate().single.widget
            as Text;
    expect(heart.data, '--');
    expect(find.byKey(const Key('live_pill')), findsOneWidget);
    expect(find.byKey(const Key('live_pause')), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    // The page ticks every second, so it never settles: pump through the
    // swipe instead.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('live_details')), findsOneWidget);
    await tester.tap(find.byKey(const Key('live_finish')));
    await tester.pumpAndSettle();
    await closeApp(tester);
  });
}
