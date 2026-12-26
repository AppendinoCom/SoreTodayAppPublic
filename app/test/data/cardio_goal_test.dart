import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/cardio_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/training_profile_providers.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/profile/training_profile.dart';

import '../support/test_database.dart';

/// The cardio coach has no goal of its own: it reads the training
/// profile's, and a goal picked in its settings is the profile's too.
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = testDatabase();
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('cardio reads the goal of the training profile', () async {
    await SettingsRepository(db).put(
      TrainingProfile.settingsKey,
      const TrainingProfile(goal: TrainingGoal.loseFat).toJson(),
    );
    final prefs = await container.read(cardioPrefsProvider.future);
    expect(prefs.goal, TrainingGoal.loseFat);
  });

  test('a goal picked for cardio changes the training profile', () async {
    await SettingsRepository(db).put(
      TrainingProfile.settingsKey,
      const TrainingProfile(sessionMinutes: 45).toJson(),
    );
    final prefs = await container.read(cardioPrefsProvider.future);
    await container
        .read(cardioPrefsProvider.notifier)
        .save(
          prefs.copyWith(
            goal: TrainingGoal.getStronger,
            standalone: prefs.standalone.copyWith(minutes: 40),
          ),
        );

    final setup = await container.read(trainingSetupProvider.future);
    expect(setup.profile.goal, TrainingGoal.getStronger);
    expect(setup.profile.sessionMinutes, 45);
    final stored = await SettingsRepository(db).all();
    expect(stored[cardioPrefsKey], isNot(contains('goal')));
    expect(CardioPrefs.fromJson(stored[cardioPrefsKey]).standalone.minutes, 40);
  });
}
