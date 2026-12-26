import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/cardio_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/free_cardio_providers.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/cardio/activity_choice.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';

import '../support/test_database.dart';

/// "Activities I do": what is left out is never suggested or planned
/// (`availableCardioProvider` feeds the suggestion of the day and the
/// week plan), yet the gym still has it for a start by hand.
void main() {
  late AppDatabase db;
  late ProviderContainer container;
  const run = CardioModality.outdoorRun;

  setUp(() async {
    db = testDatabase();
    await SettingsRepository(db)
        .put(cardioPrefsKey, const CardioPrefs(skipped: {run}).toJson());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        // No log to read: the order of the tiles is not what is tested.
        cardioActivitiesProvider.overrideWithValue(const []),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('what may be suggested leaves out what the lifter skips', () async {
    await container.read(cardioPrefsProvider.future);
    expect(container.read(gymCardioProvider), contains(run));
    expect(container.read(availableCardioProvider), isNot(contains(run)));
    expect(
      container.read(availableCardioProvider),
      contains(CardioModality.walk),
    );
  });

  test('the start tiles keep it, last', () async {
    await container.read(cardioPrefsProvider.future);
    final options = container.read(activityOptionsProvider);
    expect(options.last, const ActivityOption(run, ActivityGroup.skipped));
  });

  test('ticked again, it is offered again', () async {
    final prefs = await container.read(cardioPrefsProvider.future);
    await container
        .read(cardioPrefsProvider.notifier)
        .save(prefs.copyWith(skipped: const {}));
    expect(container.read(availableCardioProvider), contains(run));
  });
}
