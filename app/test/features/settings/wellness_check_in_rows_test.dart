import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../body_weight/body_harness.dart';

const _checkIn = Key('settings_wellness_check_in');
const _delete = Key('settings_wellness_delete');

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

Future<WellnessPrefs> _stored(WidgetTester tester, AppDatabase db) async =>
    AppPrefs.fromMap(
      (await tester.runAsync(() => SettingsRepository(db).all()))!,
    ).wellness;

CheckIn _answers(CalendarDay day) => CheckIn(
  day: day,
  soreness: 2,
  rested: 4,
  stress: 3,
  answeredAt: trainingNow,
);

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('with Wellness off: Set up Wellness opens the guide, and the '
      'daily check-in waits', (tester) async {
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _open(tester, _checkIn);
    await tester.tap(find.byKey(_checkIn), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect((await _stored(tester, db)).dailyCheckIn, isFalse);

    await _open(tester, const Key('settings_wellness_set_up'));
    await tester.tap(find.byKey(const Key('settings_wellness_set_up')));
    await tester.pumpAndSettle();
    expect(find.text('Train by how you recovered'), findsOneWidget);
  });

  testWidgets('with Wellness on: the daily check-in turns on, and Set up '
      'Wellness is gone', (tester) async {
    await SettingsRepository(db).put(WellnessPrefs.keyEnabled, true);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _open(tester, _checkIn);
    expect(find.byKey(const Key('settings_wellness_set_up')), findsNothing);
    await tester.tap(find.byKey(_checkIn));
    await tester.pumpAndSettle();
    expect((await _stored(tester, db)).dailyCheckIn, isTrue);

    await _open(tester, const Key('settings_wellness_check_in_shown'));
    await tester.tap(find.byKey(const Key('settings_wellness_check_in_shown')));
    await tester.pumpAndSettle();
    expect((await _stored(tester, db)).checkInShown, isFalse);
  });

  testWidgets('delete counts the check-ins and takes them too', (tester) async {
    final today = CalendarDay.of(trainingNow);
    await WellnessRepository(db)
        .put(WellnessDay(day: today, steps: 5000), trainingNow);
    await CheckInRepository(db).save(_answers(today));
    await CheckInRepository(db).save(_answers(today.addDays(-1)));
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _open(tester, _delete);
    expect(find.text('1 day and 2 check-ins stored'), findsOneWidget);

    await tester.tap(find.byKey(_delete));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('every stored night and check-in'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('confirm_delete_wellness')));
    await tester.pumpAndSettle();
    expect(find.text('Nothing stored'), findsOneWidget);
    final left = await tester.runAsync(() => CheckInRepository(db).all());
    expect(left, isEmpty);
  });

  testWidgets('only check-ins stored: the row counts them', (tester) async {
    await CheckInRepository(db).save(_answers(CalendarDay.of(trainingNow)));
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _open(tester, _delete);
    expect(find.text('1 check-in stored'), findsOneWidget);
  });
}
