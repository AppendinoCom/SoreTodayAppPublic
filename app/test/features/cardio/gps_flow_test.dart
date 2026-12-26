import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/gps_providers.dart';
import 'package:soretoday/data/notification_permission.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/gps/gps_fix.dart';
import 'package:soretoday/domain/cardio/gps/location_source.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';

import '../../support/fake_location_source.dart';
import '../../support/fake_notification_permission.dart';
import '../../support/first_start.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../workout/workout_harness.dart';

/// Recording an outdoor session with GPS, with the phone's location faked.
void main() {
  late AppDatabase db;
  late DateTime now;
  late FakeLocationSource location;
  late FakeNotificationPermission notifications;

  setUp(() {
    db = testDatabase();
    now = trainingNow;
    location = FakeLocationSource();
    notifications = FakeNotificationPermission(granted: false);
  });
  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester) async {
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
          locationSourceProvider.overrideWithValue(location),
          notificationPermissionProvider.overrideWithValue(notifications),
        ],
        child: const SoreTodayApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSession(WidgetTester tester) async {
    // Cardio is a quick start of the Workouts tab.
    await tapOn(tester, find.text('Workouts'));
    await tapOn(tester, find.byKey(const ValueKey('quick_cardio')));
    await tapOn(tester, find.byKey(const Key('cardio_start')));
    expect(find.byKey(const Key('cardio_segment_panel')), findsOneWidget);
  }

  /// A fix [meters] north of a made-up spot, [seconds] into the run.
  GpsFix fix(double meters, int seconds) => GpsFix(
    latitude: 47.5 + meters / 111195,
    longitude: 19,
    time: trainingNow.add(Duration(seconds: seconds)),
    accuracy: 5,
    altitude: 120,
    speed: 3,
  );

  testWidgets('asks for location only when GPS is chosen, then shows the '
      'distance live and logs the route', (tester) async {
    await pumpApp(tester);
    await openSession(tester);
    expect(location.requests, 0);
    expect(location.isReading, isFalse);

    await tapOn(tester, find.byKey(const Key('gps_track')));
    expect(location.requests, 1);
    expect(location.isReading, isFalse);

    await tapOn(tester, find.byKey(const Key('cardio_timer_toggle')));
    await leaveLiveView(tester);
    expect(location.isReading, isTrue);
    expect(location.askedBackground, isTrue);

    // Two minutes at 3 m/s: 360 m.
    for (var s = 0; s <= 120; s++) {
      now = trainingNow.add(Duration(seconds: s));
      location.push(fix(s * 3.0, s));
    }
    await tester.pump(const Duration(seconds: 1));
    final distance = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('gps_distance')),
        matching: find.textContaining('km'),
      ),
    );
    expect(distance.data, anyOf(contains('0.35'), contains('0.36')));

    // Through the segments by hand: the last ends the recording.
    while (find.byKey(const Key('cardio_timer_next')).evaluate().isNotEmpty) {
      await tapOn(tester, find.byKey(const Key('cardio_timer_next')));
    }
    expect(location.isReading, isFalse);

    // The card of a finished run stands still: no clock, no signal.
    final live = find.byKey(const Key('gps_live'));
    List<String?> shown() => [
      for (final text in tester.widgetList<Text>(
        find.descendant(of: live, matching: find.byType(Text)),
      ))
        text.data,
    ];
    expect(live, findsOneWidget);
    expect(find.byKey(const Key('gps_signal')), findsNothing);
    final atTheEnd = shown();
    now = now.add(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 2));
    expect(shown(), atTheEnd);

    final sets = await db.select(db.loggedSets).get();
    expect(sets.first.meters, closeTo(355, 12));
    final splits = [
      for (final set in sets)
        ?CardioMetrics.fromJson(jsonDecode(set.cardio ?? 'null'))?.splits,
    ];
    expect(
      splits.single,
      hasLength(1),
      reason: [for (final set in sets) '${set.meters} ${set.cardio}']
          .join('; '),
    );
    expect(await db.select(db.cardioRoutes).get(), hasLength(1));
    // The measured distance shows in its phase, and opening the phase puts
    // it in the field, ready to be corrected. Phases are never set rows.
    expect(find.byKey(const ValueKey('logged_set_line')), findsNothing);
    final line = find.byKey(const ValueKey('cardio_phase_0'));
    expect(
      find.descendant(of: line, matching: find.textContaining('0.36 km')),
      findsOneWidget,
    );
    await tapOn(tester, line);
    final fields = tester.widgetList<TextField>(
      find.byKey(const Key('phase_distance')),
    );
    expect(fields.map((field) => field.controller!.text), contains('0.36'));
    await closeApp(tester);
  });

  testWidgets('Android is asked for the notification of a recording once '
      'location is allowed', (tester) async {
    await pumpApp(tester);
    await openSession(tester);
    expect(notifications.requests, 0);
    await tapOn(tester, find.byKey(const Key('gps_track')));
    expect(notifications.requests, 1);
    await tapOn(tester, find.byKey(const Key('gps_track')));
    await tapOn(tester, find.byKey(const Key('gps_track')));
    expect(notifications.requests, 1, reason: 'already allowed');
    await closeApp(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a refused notification does not stop the recording', (
    tester,
  ) async {
    notifications.answer = false;
    await pumpApp(tester);
    await openSession(tester);
    await tapOn(tester, find.byKey(const Key('gps_track')));
    await tapOn(tester, find.byKey(const Key('cardio_timer_toggle')));
    await leaveLiveView(tester);
    expect(notifications.requests, 1);
    expect(location.isReading, isTrue);
    await closeApp(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    'no question about notifications on iOS, or without location',
    (tester) async {
      if (defaultTargetPlatform == TargetPlatform.android) {
        location.onRequest = LocationAccess.denied;
      }
      await pumpApp(tester);
      await openSession(tester);
      await tapOn(tester, find.byKey(const Key('gps_track')));
      expect(location.requests, 1);
      expect(notifications.requests, 0);
      await closeApp(tester);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('refused location says why and offers Settings or by hand', (
    tester,
  ) async {
    location.onRequest = LocationAccess.denied;
    await pumpApp(tester);
    await openSession(tester);
    await tapOn(tester, find.byKey(const Key('gps_track')));
    expect(find.byKey(const Key('gps_problem')), findsOneWidget);
    expect(find.textContaining('Allow it in Settings'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('gps_open_settings')));
    expect(location.settingsOpened, 1);
    await tapOn(tester, find.byKey(const Key('gps_by_hand')));
    expect(find.byKey(const Key('gps_problem')), findsNothing);

    await tapOn(tester, find.byKey(const Key('cardio_timer_toggle')));
    expect(location.isReading, isFalse);
    await closeApp(tester);
  });

  testWidgets('a reduced, approximate location is not used for a route', (
    tester,
  ) async {
    location.onRequest = LocationAccess.reduced;
    await pumpApp(tester);
    await openSession(tester);
    await tapOn(tester, find.byKey(const Key('gps_track')));
    expect(find.textContaining('Precise Location is off'), findsOneWidget);
    await closeApp(tester);
  });
}
