import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/features/common/formatting.dart';
import 'package:soretoday/features/program/program_overview_card.dart';
import 'package:soretoday/features/program/week_card.dart';
import 'package:soretoday/features/today/hero_frame.dart';

import '../support/app_harness.dart';
import '../support/free_app.dart';
import '../support/test_database.dart';
import '../support/under_bars.dart';
import '../support/workouts_nav.dart';

void main() {
  late AppDatabase db;
  late ProgramRepository programs;
  late WorkoutRepository workouts;

  setUp(() async {
    db = testDatabase();
    programs = ProgramRepository(db);
    workouts = WorkoutRepository(db);
    await seedFixture(db);
  });
  tearDown(() => db.close());

  Finder heroText(String text) => find.descendant(
    of: find.byType(HeroFrame),
    matching: find.textContaining(text),
  );

  Future<int> workoutCount() async =>
      (await db.select(db.workouts).get()).length;

  Future<void> openManageSheet(WidgetTester tester) async {
    await openProgramPage(tester);
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
  }

  /// Finishes every day of the cycle that is still open.
  Future<void> finishCycle() async {
    final run = (await programs.activeRun())!;
    final begun = {
      for (final workout in await workouts.ofRun('p', run.cycle))
        (workout.position!.weekNumber, workout.position!.dayId): workout,
    };
    for (var week = 1; week <= run.weekCount; week++) {
      for (final day in run.program.days) {
        final workout =
            begun[(week, day.id)] ??
            await workouts.start(
              position: run.position(week, day.id),
              at: testNow,
            );
        if (workout.completedAt == null) {
          await workouts.setCompleted(workout.id, testNow);
        }
      }
    }
  }

  testWidgets('the home screen shows the day in progress and the run', (
    tester,
  ) async {
    await pumpApp(tester, db);
    expect(heroText('P · WEEK 2 · DAY 1'), findsOneWidget);
    expect(textIn<HeroFrame>('Day 1: A'), findsOneWidget);
    expect(textIn<HeroFrame>('Continue workout'), findsOneWidget);
    expect(heroText('2 exercises'), findsOneWidget);
    // The week under the card.
    final week = find.byKey(const ValueKey('week_strip'));
    await scrollClear(
      tester,
      week,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(week, findsOneWidget);
  });

  testWidgets('skipping moves "up next" to the day after', (tester) async {
    await pumpApp(tester, db);
    await revealClear(tester, find.byKey(const Key('today_something_else')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('today_something_else')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('today_other_skip')));
    await tester.pumpAndSettle();

    expect(
      find.text('Day 1: A skipped. Next: Week 2 · Day 2: B'),
      findsOneWidget,
    );
    expect(textIn<HeroFrame>('Day 2: B'), findsOneWidget);
    expect(textIn<HeroFrame>('Start workout'), findsOneWidget);
    // A skip of its own, kept apart from where "up next" was moved to.
    final run = (await programs.activeRun())!;
    expect(
      [
        for (final day in run.skipped)
          (day.weekNumber, day.dayId, day.skippedAt),
      ],
      [(2, 'd1', testNow)],
    );
  });

  testWidgets('the program tab shows every week and where its days stand', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openProgramPage(tester);

    expect(textIn<ProgramOverviewCard>('P'), findsOneWidget);
    expect(textIn<ProgramOverviewCard>('Cycle 2'), findsOneWidget);
    expect(textIn<ProgramOverviewCard>('1/4'), findsOneWidget);
    expect(find.byType(WeekCard), findsNWidgets(2));
    expect(find.text('Current'), findsOneWidget);
    // The week the run is in is open; the other opens on a tap.
    expect(find.text('Day 2: B'), findsOneWidget);
    await tester.tap(find.text('Week 1'));
    await tester.pumpAndSettle();
    expect(find.text('Day 2: B'), findsNWidgets(2));
  });

  testWidgets('a day shows its plan and can be made the next to train', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openProgramPage(tester);
    await tester.ensureVisible(find.text('Day 2: B'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Day 2: B'));
    await tester.pumpAndSettle();

    expect(find.text('Week 2 · Block'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);
    expect(find.text('Row'), findsOneWidget);
    expect(find.text('Chest'), findsOneWidget);
    expect(find.text('WORKING SETS'), findsOneWidget);
    expect(find.textContaining(unbroken('1 × 6-8 · RIR 1')), findsOneWidget);
    expect(find.textContaining(unbroken('1 × 8-10 · light')), findsOneWidget);

    await tester.tap(find.text('Train this day next'));
    await tester.pumpAndSettle();
    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('Train this day next'), findsNothing);

    await tester.tap(find.text('Start workout'));
    await tester.pumpAndSettle();
    final started = (await workouts.ofRun(
      'p',
      2,
    )).where((workout) => workout.position!.dayId == 'd2');
    expect(started.single.position!.weekNumber, 2);
    expect(started.single.startedAt, testNow);
  });

  testWidgets('a day begun shows what is logged and goes on', (tester) async {
    await pumpApp(tester, db);
    await tester.tap(find.byKey(const Key('today_view_plan')));
    await tester.pumpAndSettle();

    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('Dip'), findsOneWidget);
    expect(find.text('Hammer'), findsOneWidget);
    expect(find.text('1 set logged'), findsOneWidget);
    expect(find.text('1/1 sets'), findsOneWidget);
    expect(find.text('Continue workout'), findsOneWidget);
  });

  testWidgets('a paused program keeps its place until it is resumed', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openManageSheet(tester);
    await tester.tap(find.text('Pause program'));
    await tester.pumpAndSettle();
    expect((await programs.activeRun())!.pausedAt, testNow);
    expect(textIn<ProgramOverviewCard>('Program paused'), findsOneWidget);

    // Starting a day of a paused program asks first.
    await tester.ensureVisible(find.text('Day 2: B'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Day 2: B'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start workout'));
    await tester.pumpAndSettle();
    expect(find.text('The program is paused'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await workouts.ofRun('p', 2), hasLength(2));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    // Paused, Today's card is the way back into the program.
    await reveal(tester, find.byType(HeroFrame));
    expect(textIn<HeroFrame>('Program paused'), findsOneWidget);
    expect(
      find.textContaining('Day 1: A in week 2 is up next'),
      findsOneWidget,
    );
    await tapOn(tester, find.text('Resume program'));
    expect((await programs.activeRun())!.pausedAt, isNull);
    expect(textIn<HeroFrame>('Continue workout'), findsOneWidget);
  });

  testWidgets('restarting a cycle asks first and deletes only that cycle', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openManageSheet(tester);
    await tester.tap(find.text('Restart cycle 2'));
    await tester.pumpAndSettle();
    expect(find.text('Restart cycle 2?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await workoutCount(), 4);

    await openManageSheet(tester);
    await tester.tap(find.text('Restart cycle 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete and restart'));
    await tester.pumpAndSettle();
    expect(await workouts.ofRun('p', 2), isEmpty);
    expect(await workoutCount(), 2);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(heroText('WEEK 1'), findsOneWidget);
    expect(textIn<HeroFrame>('Day 1: A'), findsOneWidget);
    expect(textIn<HeroFrame>('Start workout'), findsOneWidget);

    // With nothing logged there is nothing to restart.
    await openManageSheet(tester);
    expect(find.text('Nothing is logged in this cycle yet.'), findsOneWidget);
  });

  testWidgets('a new cycle starts at week 1 and keeps the log', (tester) async {
    await pumpApp(tester, db);
    await openManageSheet(tester);
    await tester.tap(find.text('Start cycle 3'));
    await tester.pumpAndSettle();
    expect(find.text('Start cycle 3?'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect((await programs.activeRun())!.cycle, 3);
    expect(await workoutCount(), 4);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(heroText('WEEK 1'), findsOneWidget);
    expect(textIn<HeroFrame>('Start workout'), findsOneWidget);
  });

  testWidgets('a finished cycle offers the next one', (tester) async {
    await finishCycle();
    await pumpApp(tester, db);
    expect(textIn<HeroFrame>('Cycle finished'), findsOneWidget);
    expect(find.textContaining('4 of 4 workouts done'), findsOneWidget);

    await tester.tap(textIn<HeroFrame>('Start cycle 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(heroText('WEEK 1'), findsOneWidget);
    expect(textIn<HeroFrame>('Day 1: A'), findsOneWidget);
  });
}
