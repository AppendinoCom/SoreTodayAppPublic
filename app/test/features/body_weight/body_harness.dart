import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/body_providers.dart';
import 'package:soretoday/data/body_weight_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_providers.dart';
import 'package:soretoday/data/photo_picker.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_reminders.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/common/keep_screen_awake.dart';
import 'package:soretoday/features/workout/rest/rest_signals.dart';

import '../../support/fake_health_store.dart';
import '../../support/first_start.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../week_plan/week_harness.dart';
import '../workout/workout_harness.dart';
import '../../support/under_bars.dart';

/// The whole app at [trainingNow] over [db], with the phone's health store,
/// camera and photo folder replaced.
Future<void> pumpBodyApp(
  WidgetTester tester,
  AppDatabase db, {
  FakeHealthStore? health,
  Directory? photoFolder,
  PickPhoto? pickPhoto,
  bool dark = false,
  List<Override> overrides = const [],
}) async {
  await SettingsRepository(db).put(AppPrefs.keyTimerEnabled, false);
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.platformBrightnessTestValue = dark
      ? Brightness.dark
      : Brightness.light;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  var ids = 0;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...skipFirstStart,
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => trainingNow),
        restSignalsProvider.overrideWithValue(FakeRestSignals()),
        workoutRemindersProvider.overrideWithValue(FakeReminders()),
        screenWakeProvider.overrideWithValue((on) async {}),
        weighInIdProvider.overrideWithValue(countingIds()),
        bodyIdProvider.overrideWithValue((prefix) => '$prefix-${++ids}'),
        healthStoreProvider.overrideWithValue(health ?? FakeHealthStore()),
        if (photoFolder != null)
          progressPhotoFolderProvider.overrideWithValue(
            () async => photoFolder,
          ),
        if (pickPhoto != null) pickPhotoProvider.overrideWithValue(pickPhoto),
        ...overrides,
      ],
      child: const SoreTodayApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Shows the Body page of Progress, where the body weight card is.
Future<void> showProgress(WidgetTester tester) =>
    openProgressGroup(tester, 'body');

/// Opens the Body screen from the card on Progress.
Future<void> openBody(WidgetTester tester) async {
  await showProgress(tester);
  final card = find.byKey(const Key('body_weight_card'));
  // Progress builds its cards as they scroll near.
  await scrollClear(
    tester,
    card,
    200,
    scrollable: find.byType(Scrollable).hitTestable().first,
  );
  await revealClear(tester, card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}
