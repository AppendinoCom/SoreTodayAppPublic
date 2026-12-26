import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/l10n/generated/app_localizations_en.dart';

import '../../support/app_harness.dart';
import '../../support/free_app.dart' show tapOn;
import '../../support/test_database.dart';
import '../../support/training_app.dart';

/// Ten days, the fifth and the tenth of them rest, twice over: a plan that
/// counts in cycles, not in weeks.
final Program _tenDays = Program.fromJson({
  'id': 'ten',
  'name': 'Ten days',
  'days': [
    for (var n = 1; n <= 10; n++)
      {
        'id': 'd$n',
        'name': 'Day $n',
        'slots': [
          if (n % 5 != 0) {'id': 'd$n.a', 'exercise': 'squat'},
        ],
      },
  ],
  'weeks': [
    {'label': 'Build'},
    {'label': 'Build'},
  ],
});

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> follow(WidgetTester tester, {int cycle = 1}) async {
    final programs = ProgramRepository(db);
    await programs.save(_tenDays);
    await programs.activate('ten', cycle: cycle, at: testNow);
    await pumpApp(tester, db);
  }

  testWidgets('Today counts the workouts of the cycle, not of the week', (
    tester,
  ) async {
    await follow(tester);

    expect(find.textContaining('0 of 8 workouts this cycle'), findsOneWidget);
    expect(find.textContaining('lifting days'), findsNothing);
    expect(find.text('TEN DAYS · CYCLE 1 · DAY 1'), findsOneWidget);
    expect(
      find.textContaining(RegExp('week 1', caseSensitive: false)),
      findsNothing,
    );
  });

  testWidgets('Workouts says the cycle and how often a week it trains', (
    tester,
  ) async {
    await follow(tester);
    await openTab(tester, 'Workouts');

    expect(find.text('Cycle 1 of 2 · 6 days a week'), findsOneWidget);
  });

  testWidgets('its page names cycles only as the parts of the plan', (
    tester,
  ) async {
    await follow(tester);
    await openTab(tester, 'Workouts');
    await tapOn(tester, find.byKey(const ValueKey('wk_open_program')));

    expect(find.text('Cycle 1 of 2'), findsOneWidget);
    expect(find.text('Cycles'), findsOneWidget);
    expect(find.text('This cycle: Normal'), findsOneWidget);
    expect(find.text('Run 1'), findsNothing);
    expect(
      find.textContaining(RegExp('week 1', caseSensitive: false)),
      findsNothing,
    );
  });

  testWidgets('the second time through it is a second run', (tester) async {
    await follow(tester, cycle: 2);
    await openTab(tester, 'Workouts');
    await tapOn(tester, find.byKey(const ValueKey('wk_open_program')));

    expect(find.text('Cycle 1 of 2'), findsOneWidget);
    expect(find.text('Run 2'), findsOneWidget);
  });

  test('a program of weeks keeps its words', () {
    final l10n = AppLocalizationsEn();
    expect(l10n.wkWeekOf('week', 3, 12), 'Week 3 of 12');
    expect(l10n.cycleLabel('week', 2), 'Cycle 2');
    expect(l10n.startCycle('cycle', 2), 'Start run 2');
    expect(l10n.thCycleWorkouts(0, 1), '0 of 1 workout this cycle');
  });
}
