import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../workout/workout_harness.dart';
import 'cardio_app.dart';

/// "I hate outdoor running": a lifter unticks it under Activities I do,
/// and the suggestion of the day is no run outside any more.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Finder inSuggestion(String text) => find.descendant(
    of: find.byKey(const Key('cardio_suggestion')),
    matching: find.textContaining(text),
  );

  testWidgets('unticking a run outside keeps it out of the suggestion', (
    tester,
  ) async {
    await pumpCardioApp(
      tester,
      db,
      now: () => trainingNow,
      signals: FakeRestSignals(),
    );
    await openCardio(tester);
    // General fitness starts the week with a run outside.
    expect(inSuggestion('Run outside'), findsWidgets);

    await tapOn(tester, find.byKey(const Key('cardio_settings')));
    expect(find.text('ACTIVITIES I DO'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('cardio_activities_i_do')));
    await tapOn(tester, find.text('Run outside').last);
    await tapOn(tester, find.text('Done'));
    expect(find.text('All but Run outside'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('cardio_settings_save')));

    expect(inSuggestion('Run outside'), findsNothing);
    final stored = await SettingsRepository(db).all();
    expect(CardioPrefs.fromJson(stored[cardioPrefsKey]).skipped, {
      CardioModality.outdoorRun,
    });
  });

  testWidgets('swiping the settings away keeps what was unticked', (
    tester,
  ) async {
    await pumpCardioApp(
      tester,
      db,
      now: () => trainingNow,
      signals: FakeRestSignals(),
    );
    await openCardio(tester);

    await tapOn(tester, find.byKey(const Key('cardio_settings')));
    await tapOn(tester, find.byKey(const Key('cardio_activities_i_do')));
    await tapOn(tester, find.text('Run outside').last);
    await tapOn(tester, find.text('Done'));
    // No Save: the sheet is dragged down, which closes it without asking.
    // From the sheet's top edge, above what scrolls in it.
    final top = tester.getRect(find.byType(BottomSheet)).topCenter;
    await tester.flingFrom(
      top + const Offset(0, 2),
      const Offset(0, 1200),
      3000,
    );
    await tester.pumpAndSettle();

    expect(find.text('ACTIVITIES I DO'), findsNothing);
    expect(inSuggestion('Run outside'), findsNothing);
    final stored = await SettingsRepository(db).all();
    expect(CardioPrefs.fromJson(stored[cardioPrefsKey]).skipped, {
      CardioModality.outdoorRun,
    });
  });
}
