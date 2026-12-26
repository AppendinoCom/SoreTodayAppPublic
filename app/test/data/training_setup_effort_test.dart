import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/training_profile_providers.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../support/test_database.dart';

/// Plans are made without effort targets while the lifter does not track
/// effort; the profile's own wish is kept for when they turn it on.
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = testDatabase();
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    await SettingsRepository(db).put(
      TrainingProfile.settingsKey,
      const TrainingProfile(prescribeRir: true).toJson(),
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('tracked, plans aim for the effort the profile asks for', () async {
    final setup = await container.read(trainingSetupProvider.future);
    expect(setup.tracksEffort, isTrue);
    expect(setup.profile.prescribeRir, isTrue);
  });

  test('not tracked, plans have no effort targets and the profile keeps '
      'its wish', () async {
    await SettingsRepository(db).put(AppPrefs.keyTrackEffort, false);
    final setup = await container.read(trainingSetupProvider.future);
    expect(setup.profile.prescribeRir, isFalse);
    expect(setup.ownProfile.prescribeRir, isTrue);

    await container
        .read(trainingSetupProvider.notifier)
        .saveProfile(setup.ownProfile.copyWith(sessionMinutes: 50));
    final saved = TrainingProfile.fromJson(
      (await SettingsRepository(db).all())[TrainingProfile.settingsKey],
    );
    expect(saved.prescribeRir, isTrue);
    expect(saved.sessionMinutes, 50);
  });
}
