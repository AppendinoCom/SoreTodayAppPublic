import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../body_weight/body_harness.dart';

const _adjusts = Key('settings_wellness_adjusts');
const _applies = Key('settings_wellness_applies');

/// Profile → Wellness, scrolled to [row].
Future<void> _open(WidgetTester tester, Key row) async {
  await tester.tap(
    find.descendant(
      of: find.byType(FloatingTabBar),
      matching: find.text('Profile'),
    ),
  );
  await tester.pumpAndSettle();
  await scrollClear(
    tester,
    find.byKey(const Key('settings_wellness')),
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(find.byKey(const Key('settings_wellness')));
  await tester.pumpAndSettle();
  await scrollClear(
    tester,
    find.byKey(row),
    300,
    scrollable: find.descendant(
      of: find.byKey(const Key('wellness_settings')),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
}

Future<WellnessPrefs> _stored(AppDatabase db) async =>
    AppPrefs.fromMap(await SettingsRepository(db).all()).wellness;

/// Profile → Wellness, group *Training* (READINESS_PLAN.md §11.9).
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await SettingsRepository(db).put(WellnessPrefs.keyEnabled, true);
  });
  tearDown(() => db.close());

  testWidgets('Training sits between On Today and On the Wellness tab', (
    tester,
  ) async {
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _open(tester, _applies);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('On Today'), lessThan(top('Training')));
    expect(top('Training'), lessThan(top('On the Wellness tab')));
    expect(
      top('Training'),
      lessThan(tester.getTopLeft(find.byKey(_adjusts)).dy),
    );
    expect(find.text('Readiness adjusts your training'), findsOneWidget);
    expect(
      find.text('Offers held weights or a lighter session on a lower day'),
      findsOneWidget,
    );
    expect(find.text('Apply changes'), findsOneWidget);
    expect(find.text('Ask each day'), findsOneWidget);
  });

  testWidgets('Apply changes opens a sheet; On its own is kept', (
    tester,
  ) async {
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _open(tester, _applies);
    await tester.tap(find.byKey(_applies));
    await tester.pumpAndSettle();
    expect(
      find.text('When Readiness suggests held weights or a lighter session.'),
      findsOneWidget,
    );
    expect(
      find.text('Today asks once; you choose. It lasts that day only.'),
      findsOneWidget,
    );
    expect(find.textContaining('Only once your normal is learned'), findsOne);

    await tester.tap(find.text('On its own'));
    await tester.pumpAndSettle();
    expect((await _stored(db)).readinessApplies, ReadinessApplies.auto);
    expect(find.text('On its own'), findsOneWidget);
    expect(find.text('Once your normal is learned'), findsOneWidget);
  });

  testWidgets('with Readiness not adjusting, Apply changes is dimmed', (
    tester,
  ) async {
    await SettingsRepository(db).put(WellnessPrefs.keyReadinessAdjusts, false);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _open(tester, _applies);
    final dimmed = tester.widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.byKey(_applies),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    );
    expect(dimmed.opacity, lessThan(1));
    await tester.tap(find.byKey(_applies), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(
      find.text('Today asks once; you choose. It lasts that day only.'),
      findsNothing,
    );
    expect((await _stored(db)).readinessApplies, ReadinessApplies.ask);
  });

  testWidgets('Delete wellness data deletes the day\'s answers too', (
    tester,
  ) async {
    final today = CalendarDay.of(trainingNow);
    await WellnessRepository(db)
        .put(WellnessDay(day: today, steps: 5000), trainingNow);
    final settings = SettingsRepository(db);
    for (var ago = 0; ago < 2; ago++) {
      await settings.put(
        ReadinessAnswers.settingsKeyOf(today.addDays(-ago)),
        const ReadinessAnswer(
          level: ReadinessLevel.lighter,
          choice: ReadinessChoice.lighter,
          score: 28,
        ).toJson(),
      );
    }
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _open(tester, const Key('settings_wellness_delete'));
    await tester.tap(find.byKey(const Key('settings_wellness_delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_delete_wellness')));
    await tester.pumpAndSettle();
    final stored = (await tester.runAsync(settings.all))!;
    expect(
      stored.keys.where((k) => k.startsWith(ReadinessAnswers.settingsPrefix)),
      isEmpty,
    );
    // Other settings stay.
    expect(stored[WellnessPrefs.keyEnabled], isTrue);
  });
}
