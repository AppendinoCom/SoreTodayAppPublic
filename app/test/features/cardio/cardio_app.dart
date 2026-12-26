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
import 'package:soretoday/features/workout/rest/rest_signals.dart';

import '../../support/first_start.dart';
import '../../support/free_app.dart';
import '../workout/workout_harness.dart';

/// The app on a tall phone with the run and treadmill exercises, the
/// rest timer off and [settings] stored first, at [now()].
Future<void> pumpCardioApp(
  WidgetTester tester,
  AppDatabase db, {
  required DateTime Function() now,
  required FakeRestSignals signals,
  Map<String, Object?> settings = const {},
}) async {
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
  final repository = SettingsRepository(db);
  await repository.put(AppPrefs.keyTimerEnabled, false);
  await repository.put(
    TrainingProfile.settingsKey,
    const TrainingProfile(goal: TrainingGoal.generalFitness).toJson(),
  );
  for (final MapEntry(:key, :value) in settings.entries) {
    await repository.put(key, value);
  }
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...skipFirstStart,
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(now),
        restSignalsProvider.overrideWithValue(signals),
      ],
      child: const SoreTodayApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// From Workouts to the Cardio screen.
Future<void> openCardio(WidgetTester tester) async {
  await tapOn(tester, find.text('Workouts'));
  await tapOn(tester, find.byKey(const ValueKey('quick_cardio')));
}
