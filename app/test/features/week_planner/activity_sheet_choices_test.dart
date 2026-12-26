import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import '../../support/activity_sheet.dart';
import '../../support/fitbod_app.dart';
import '../../support/reveal.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

/// Saturday 5 December 2026 ([trainingNow]).
final _saturday = CalendarDay(2026, 12, 5);

Finder _key(String key) => find.byKey(ValueKey(key));

/// A lifter's gym: a rower among the weights.
const _rowingGym = Gym(
  id: 'row',
  name: 'Row Club',
  equipment: {'barbell', 'weight-plates', 'bench', 'rowing-machine'},
);

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedGymLibrary(db);
    await seedGyms(db, [_rowingGym], active: _rowingGym);
    // Activities I do: rowing and running only.
    await SettingsRepository(db).put(
      cardioPrefsKey,
      CardioPrefs(
        skipped: {
          for (final m in CardioModality.values)
            if (m != CardioModality.rowing && m != CardioModality.outdoorRun) m,
        },
      ).toJson(),
    );
  });
  tearDown(() => db.close());

  Future<void> openSheet(WidgetTester tester, {Size? size}) async {
    await pumpFitbodApp(tester, db);
    if (size != null) {
      tester.view.physicalSize = size * 3;
      await tester.pumpAndSettle();
    }
    await pushRoute(tester, generateRoute);
    await reveal(tester, _key('gen_add_activity'));
    await tester.tap(_key('gen_add_activity'));
    await tester.pumpAndSettle();
  }

  testWidgets('rowing from the gym and cardio settings is a first choice, '
      'and is saved as a rower', (tester) async {
    await openSheet(tester);
    expect(_key('act_pick_rowing'), findsOneWidget);
    expect(_key('act_pick_strength'), findsOneWidget);
    // Not done by the lifter: behind More activities.
    expect(_key('act_pick_swim'), findsNothing);
    expect(_key('act_pick_rest'), findsNothing);
    await tester.tap(_key('act_pick_rowing'));
    await tester.pumpAndSettle();
    // A row has a distance.
    expect(_key('act_km'), findsOneWidget);
    await tester.tap(_key('act_save'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final saved = (await PlannedSessionRepository(db).week(_saturday)).single;
    expect(saved.activity!.cardioModality, CardioModality.rowing);
    expect(saved.cardio?.modality, CardioModality.rowing);
    await closeApp(tester);
  });

  testWidgets('everything else is under More activities', (tester) async {
    await openSheet(tester);
    await tester.tap(_key('act_more'));
    await tester.pumpAndSettle();
    expect(find.text('More activities'), findsWidgets);
    expect(find.text('Swim'), findsOneWidget);
    expect(find.text('Rest day'), findsOneWidget);
    await tester.tap(find.text('Rest day'));
    await tester.pumpAndSettle();
    // Picked from More, it joins the rows, ticked.
    expect(_key('act_pick_rest'), findsOneWidget);
    await tester.tap(_key('act_save'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    final saved = (await PlannedSessionRepository(db).week(_saturday)).single;
    expect(saved.kind, PlannedKind.rest);
    await closeApp(tester);
  });

  for (final size in [const Size(375, 667), const Size(320, 568)]) {
    testWidgets('on a small phone ($size) nothing is cut off and Save shows', (
      tester,
    ) async {
      await openSheet(tester, size: size);
      expect(tester.takeException(), isNull);
      // The day in full, on one line that fits.
      expect(find.text('Sunday 6 December'), findsOneWidget);
      expect(find.text('Tomorrow'), findsOneWidget);
      final day = tester.getRect(_key('act_when_day'));
      expect(day.right, lessThanOrEqualTo(size.width));
      // The one primary action stays on screen.
      final save = tester.getRect(_key('act_save'));
      expect(save.bottom, lessThanOrEqualTo(size.height));
      // Each choice is one line.
      for (final row
          in find
              .byWidgetPredicate((w) => '${w.key}'.contains('act_pick_'))
              .evaluate()) {
        expect(tester.getSize(find.byWidget(row.widget)).height, lessThan(60));
      }
      await pickActivityDay(tester, 'Wednesday 9 December');
      expect(find.text('Wednesday 9 December'), findsOneWidget);
      await closeApp(tester);
    });
  }
}
