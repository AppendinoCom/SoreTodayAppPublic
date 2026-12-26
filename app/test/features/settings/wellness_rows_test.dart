import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/sync/account_store.dart';
import 'package:soretoday/data/sync/erasure_store.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/settings/wellness_prefs.dart';
import 'package:soretoday/domain/sync/erased_part.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../body_weight/body_harness.dart';

const _allow = Key('settings_wellness_allow');
const _delete = Key('settings_wellness_delete');

/// Profile → Wellness, then [row] on that page.
Future<void> _openHealth(WidgetTester tester, Key row) async {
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

Future<void> _wellnessOn(AppDatabase db) =>
    SettingsRepository(db).put(WellnessPrefs.keyEnabled, true);

/// Last night in the store: asleep 23:00 to 07:00.
FakeHealthStore _storeWithANight() {
  final today = CalendarDay.of(trainingNow);
  return FakeHealthStore()
    ..sleepSamples.add(
      SleepStageSample(
        start: today.addDays(-1).at(23, 0),
        end: today.at(7, 0),
        stage: SleepStage.asleep,
        source: 'watch',
      ),
    );
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('the page title starts below the back button', (tester) async {
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openHealth(tester, const Key('settings_wellness_master'));
    final title = find.descendant(
      of: find.byKey(const Key('wellness_settings')),
      matching: find.text('Wellness'),
    );
    await tester.drag(
      find.byKey(const Key('wellness_settings')),
      const Offset(0, 600),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(title.first).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(BackButton)).dy),
    );
  });

  testWidgets('connected before Wellness: one row asks, then reads back', (
    tester,
  ) async {
    await HealthLog(db).enable(trainingNow);
    await _wellnessOn(db);
    final store = _storeWithANight();
    await pumpBodyApp(tester, db, health: store);
    await _openHealth(tester, _allow);
    expect(find.text('Allow sleep and heart data'), findsOneWidget);
    expect(store.wellnessAccessAsks, 0);

    await tester.tap(find.byKey(_allow));
    await tester.pumpAndSettle();
    expect(store.wellnessAccessAsks, 1);
    // Asked once: the row is gone, whatever Apple Health was told.
    expect(find.byKey(_allow), findsNothing);
    final days = await tester.runAsync(() => WellnessRepository(db).all());
    expect(days!.single.sleep!.asleepMinutes, 480);
    await scrollClear(
      tester,
      find.byKey(_delete),
      300,
      scrollable: find.descendant(
        of: find.byKey(const Key('wellness_settings')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('1 day stored'), findsOneWidget);
  });

  testWidgets('a new connection asks for everything at once: no row', (
    tester,
  ) async {
    await _wellnessOn(db);
    final store = _storeWithANight();
    await pumpBodyApp(tester, db, health: store);
    await _openHealth(tester, const Key('settings_health'));
    await tester.tap(find.byKey(const Key('settings_health')));
    await tester.pumpAndSettle();
    expect(store.accessAsks, 1);
    expect(store.accessAsksWithWellness, 1);
    expect(store.wellnessAccessAsks, 0);
    expect(find.byKey(_allow), findsNothing);
    final days = await tester.runAsync(() => WellnessRepository(db).all());
    expect(days, hasLength(1));
  });

  testWidgets('with Wellness off, connecting asks only for workouts and '
      'body weight', (tester) async {
    final store = _storeWithANight();
    await pumpBodyApp(tester, db, health: store);
    await _openHealth(tester, const Key('settings_health'));
    await tester.tap(find.byKey(const Key('settings_health')));
    await tester.pumpAndSettle();
    expect(store.accessAsks, 1);
    expect(store.accessAsksWithWellness, 0);
    final asked = await tester.runAsync(
      () => HealthLog(db).since(HealthRecordKind.wellnessAccess),
    );
    expect(asked, isNull);
    final days = await tester.runAsync(() => WellnessRepository(db).all());
    expect(days, isEmpty);
  });

  testWidgets('Wellness turned on after connecting: the switch asks nothing, '
      'the row asks once', (tester) async {
    final store = _storeWithANight();
    await pumpBodyApp(tester, db, health: store);
    await _openHealth(tester, const Key('settings_health'));
    await tester.tap(find.byKey(const Key('settings_health')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('wellness_settings')),
      const Offset(0, 600),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_wellness_master')));
    await tester.pumpAndSettle();
    expect(store.accessAsks, 1);
    expect(store.wellnessAccessAsks, 0);

    expect(find.byKey(_allow), findsOneWidget);
    await tester.tap(find.byKey(_allow));
    await tester.pumpAndSettle();
    expect(store.wellnessAccessAsks, 1);
    expect(find.byKey(_allow), findsNothing);
  });

  testWidgets('with the integration off there is no question', (tester) async {
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openHealth(tester, const Key('settings_health'));
    expect(find.byKey(_allow), findsNothing);
  });

  testWidgets('delete asks first, then removes the stored days', (
    tester,
  ) async {
    final today = CalendarDay.of(trainingNow);
    for (var ago = 0; ago < 3; ago++) {
      await WellnessRepository(db)
          .put(WellnessDay(day: today.addDays(-ago), steps: 5000), trainingNow);
    }
    await AccountStore(db).adopt('lifter', sendAll: false);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openHealth(tester, _delete);
    expect(find.text('3 days stored'), findsOneWidget);

    await tester.tap(find.byKey(_delete));
    await tester.pumpAndSettle();
    expect(find.text('Delete wellness data?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('3 days stored'), findsOneWidget);

    await tester.tap(find.byKey(_delete));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_delete_wellness')));
    await tester.pumpAndSettle();
    expect(find.text('Nothing stored'), findsOneWidget);
    final days = await tester.runAsync(() => WellnessRepository(db).all());
    expect(days, isEmpty);
    // The account's server is to erase what it holds of them, too.
    final owed = await tester.runAsync(() => ErasureStore(db).owed('lifter'));
    expect(owed, {ErasedPart.wellness});
  });

  testWidgets('with Wellness off nothing is read and no question asked', (
    tester,
  ) async {
    await HealthLog(db).enable(trainingNow);
    final store = _storeWithANight();
    await pumpBodyApp(tester, db, health: store);
    await _openHealth(tester, const Key('settings_health'));
    expect(find.byKey(_allow), findsNothing);
    expect(
      find.text('Still writes your workouts and body weight'),
      findsOneWidget,
    );
    final days = await tester.runAsync(() => WellnessRepository(db).all());
    expect(days, isEmpty);
  });

  testWidgets(
    'the master switch turns Wellness on and its cards come to life',
    (tester) async {
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openHealth(tester, const Key('settings_wellness_master'));
      expect(find.text('Off'), findsWidgets);
      expect(
        find.byKey(const Key('settings_wellness_soreness')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('settings_wellness_master')));
      await tester.pumpAndSettle();
      expect(find.text('All of it in one place'), findsOneWidget);
      // The fifth tab is there now.
      expect(
        find.descendant(
          of: find.byType(FloatingTabBar),
          matching: find.text('Wellness'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('without a health store the question is not offered', (
    tester,
  ) async {
    await HealthLog(db).enable(trainingNow);
    await pumpBodyApp(
      tester,
      db,
      health: FakeHealthStore(state: HealthAvailability.unavailable),
    );
    await _openHealth(tester, _delete);
    expect(find.byKey(_allow), findsNothing);
  });

  testWidgets('the Sleep row says what it needs, and switches the card', (
    tester,
  ) async {
    await _wellnessOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    const row = Key('settings_wellness_sleep');
    await _openHealth(tester, row);
    // No store, no stored day, no check-in: the row says what it needs.
    expect(
      find.descendant(
        of: find.byKey(row),
        matching: find.text('Needs a watch or the check-in'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(row));
    await tester.pumpAndSettle();
    final stored = await tester.runAsync(() => SettingsRepository(db).all());
    expect(stored![WellnessPrefs.keySleepShown], isFalse);
  });

  testWidgets('the Energy row says what it needs, and switches the card', (
    tester,
  ) async {
    await _wellnessOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    const row = Key('settings_wellness_energy');
    await _openHealth(tester, row);
    expect(
      find.descendant(
        of: find.byKey(row),
        matching: find.text('Needs a Readiness and a wake time'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(row));
    await tester.pumpAndSettle();
    final stored = await tester.runAsync(() => SettingsRepository(db).all());
    expect(stored![WellnessPrefs.keyEnergyShown], isFalse);
  });

  testWidgets('the check-in row is Check-in and stress', (tester) async {
    await _wellnessOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    const row = Key('settings_wellness_check_in_shown');
    await _openHealth(tester, row);
    expect(
      find.descendant(
        of: find.byKey(row),
        matching: find.text('Check-in and stress'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(row),
        matching: find.text('Needs the check-in'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the Biological age row says what it needs, and switches the '
      'card', (tester) async {
    await _wellnessOn(db);
    await SettingsRepository(db).put(WellnessPrefs.keyDailyCheckIn, true);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    const row = Key('settings_wellness_biological_age');
    await _openHealth(tester, row);
    // The check-in gives sleep; the birth year is still missing.
    expect(
      find.descendant(
        of: find.byKey(row),
        matching: find.text('Needs your birth year'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(row));
    await tester.pumpAndSettle();
    final stored = await tester.runAsync(() => SettingsRepository(db).all());
    expect(stored![WellnessPrefs.keyBiologicalAgeShown], isFalse);
  });

  testWidgets('without a watch or the check-in the row asks for nights', (
    tester,
  ) async {
    await _wellnessOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    const row = Key('settings_wellness_biological_age');
    await _openHealth(tester, row);
    expect(
      find.descendant(
        of: find.byKey(row),
        matching: find.text('Needs 7 nights from a watch or the check-in'),
      ),
      findsOneWidget,
    );
  });
}
