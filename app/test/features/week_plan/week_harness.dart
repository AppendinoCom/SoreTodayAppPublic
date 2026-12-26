import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/body_weight_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_reminders.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/common/keep_screen_awake.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';

import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../workout/workout_harness.dart';
import '../../support/first_start.dart';

/// Reminders that only remember what they were asked.
class FakeReminders implements WorkoutReminders {
  FakeReminders({this.allow = true});

  final bool allow;
  int permissionAsks = 0;
  List<DateTime>? scheduled;
  String? title;
  int cancels = 0;

  @override
  Future<bool> requestPermission() async {
    permissionAsks++;
    return allow;
  }

  @override
  Future<void> schedule(
    List<DateTime> times, {
    required String title,
    required String body,
  }) async {
    scheduled = times;
    this.title = title;
  }

  @override
  Future<void> cancelAll() async {
    cancels++;
    scheduled = null;
  }
}

/// The whole app at [trainingNow] (Saturday 5 December 2026) over [db],
/// with the rest timer off and the phone's notifications and
/// screen lock replaced: [wakes] records every change of the screen lock.
Future<void> pumpWeekApp(
  WidgetTester tester,
  AppDatabase db, {
  FakeReminders? reminders,
  List<bool>? wakes,
}) async {
  final settings = SettingsRepository(db);
  await settings.put(AppPrefs.keyTimerEnabled, false);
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
        workoutRemindersProvider.overrideWithValue(
          reminders ?? FakeReminders(),
        ),
        screenWakeProvider.overrideWithValue((on) async => wakes?.add(on)),
        weighInIdProvider.overrideWithValue(countingIds()),
      ],
      child: const SoreTodayApp(),
    ),
  );
  await tester.pumpAndSettle();
}
