import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/program/library/day_pane.dart';
import 'package:soretoday/features/program/program_day_screen.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/features/today/today_plan_check.dart';
import 'package:soretoday/features/today/week_strip_card.dart';

import '../../support/app_harness.dart';
import '../../support/duo.dart';
import '../../support/test_database.dart';

/// The tabs of the app in the three windows of iPhone Duo.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester, Posture posture) async {
    await seedFixture(db);
    await pumpApp(tester, db);
    await fold(tester, posture);
  }

  Future<void> goTo(WidgetTester tester, String tab) async {
    await tester.tap(find.text(tab).last);
    await tester.pumpAndSettle();
  }

  for (final posture in [Posture.closed, Posture.openLying]) {
    testWidgets('${posture.name}: the tabs stand on the rail, clear of the '
        'content', (tester) async {
      await open(tester, posture);

      expect(find.byType(FloatingTabBar), findsNothing);
      final tabs = tester.getRect(find.byType(RailTabBar));
      expect(tabs.left, greaterThanOrEqualTo(posture.contentRight));
      expect(tabs.right, lessThanOrEqualTo(posture.size.width));
      expect(tabs.bottom, posture.size.height - posture.padding.bottom);

      for (final tab in ['Workouts', 'Progress', 'Profile', 'Today']) {
        await goTo(tester, tab);
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  }

  testWidgets('closed: five tabs leave room for the buttons of a page', (
    tester,
  ) async {
    await SettingsRepository(db).put(WellnessPrefs.keyEnabled, true);
    await open(tester, Posture.closed);
    await goTo(tester, 'Workouts');

    final tabs = tester.getRect(find.byType(RailTabBar));
    final buttons = tester.getRect(find.byKey(const ValueKey('page_rail')));
    expect(find.text('Wellness'), findsWidgets);
    expect(buttons.top, greaterThanOrEqualTo(173));
    // Room for the way back and two actions more.
    expect(tabs.top - buttons.top, greaterThan(3 * 48 + 2 * 2));
    await goTo(tester, 'Wellness');
    expect(tester.takeException(), isNull);
  });

  testWidgets('open upright: the tabs float in the middle of the bottom', (
    tester,
  ) async {
    await open(tester, Posture.openUpright);

    expect(find.byType(RailTabBar), findsNothing);
    final tabs = tester.getRect(find.byType(FloatingTabBar));
    expect(tabs.center.dx, Posture.openUpright.size.width / 2);
    expect(find.byKey(const ValueKey('page_rail')), findsNothing);
    for (final tab in ['Workouts', 'Progress', 'Profile', 'Today']) {
      await goTo(tester, tab);
      expect(tester.takeException(), isNull, reason: tab);
    }
  });

  testWidgets('Today: the week beside the card on a wide window, beside the '
      'plan check on a tall one', (tester) async {
    await open(tester, Posture.openLying);
    const middle = 951 / 2;
    expect(
      tester.getRect(find.byType(WeekStripCard)).left,
      greaterThan(middle),
    );

    await fold(tester, Posture.openUpright);
    await tester.scrollUntilVisible(
      find.byType(WeekStripCard),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final week = tester.getRect(find.byType(WeekStripCard));
    final check = tester.getRect(find.byType(TodayPlanCheck));
    expect(week.right, lessThan(check.left));
    expect(week.top, check.top);

    // The link to the week ends where the card's content does.
    final link = tester.getRect(find.byKey(const ValueKey('wp_today_open')));
    expect(week.right - link.right, lessThan(24));
  });

  testWidgets('Workouts: a day picked on a wide window shows beside the '
      'library, on others it opens its page', (tester) async {
    await open(tester, Posture.openLying);
    await goTo(tester, 'Workouts');

    Finder inPane(String text) =>
        find.descendant(of: find.byType(DayPane), matching: find.text(text));
    expect(inPane('Day 1: A'), findsOneWidget);
    await tester.tap(find.text('Day 2: B'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramDayScreen), findsNothing);
    expect(inPane('Day 2: B'), findsOneWidget);
    expect(inPane('Day 1: A'), findsNothing);

    await fold(tester, Posture.closed);
    expect(find.byType(DayPane), findsNothing);
    await tester.tap(find.text('Day 2: B'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramDayScreen), findsOneWidget);
  });

  testWidgets('Workouts: the program and the routines start in line on a '
      'tall window', (tester) async {
    await open(tester, Posture.openUpright);
    await goTo(tester, 'Workouts');

    final program = tester.getRect(find.text('Program'));
    final routines = tester.getRect(find.text('My routines'));
    expect(program.right, lessThan(routines.left));
    expect(program.top, routines.top);
  });

  testWidgets('Workouts: search stands on the rail closed, above the library '
      'open', (tester) async {
    await open(tester, Posture.closed);
    await goTo(tester, 'Workouts');
    final search = find.byKey(const ValueKey('wk_search'));
    expect(
      tester.getCenter(search).dx,
      greaterThan(Posture.closed.contentRight),
    );

    await fold(tester, Posture.openLying);
    expect(tester.getCenter(search).dx, lessThan(951 / 2));
  });
}
