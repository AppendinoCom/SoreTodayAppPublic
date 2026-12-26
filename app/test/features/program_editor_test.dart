import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/features/common/formatting.dart';

import '../support/app_harness.dart';
import '../support/test_database.dart';
import '../support/under_bars.dart';
import '../support/workouts_nav.dart';

const _set = PlannedSet(reps: RepTarget.range(6, 8), rir: 1, restSeconds: 120);

/// Three weeks of one day with one exercise, every set with a RIR.
const _program = Program(
  id: 't',
  name: 'Three',
  days: [
    Routine(
      id: 'd1',
      name: 'Push',
      slots: [
        Slot(id: 'press', exerciseId: 'press', sets: [_set, _set, _set]),
      ],
    ),
  ],
  weeks: [ProgramWeek(), ProgramWeek(), ProgramWeek()],
);

void main() {
  late AppDatabase db;
  late ProgramRepository programs;

  setUp(() async {
    db = testDatabase();
    programs = ProgramRepository(db);
    await ExerciseRepository(db).saveAll(const [
      Exercise(id: 'press', name: 'Bench Press', primaryMuscles: ['Chest']),
      Exercise(id: 'dip', name: 'Dip', primaryMuscles: ['Chest']),
    ]);
    await programs.save(_program);
    await programs.switchTo('t', at: testNow);
  });
  tearDown(() => db.close());

  /// The day as the run shows it in each of the three weeks.
  Future<List<Routine>> weeks() async {
    final run = (await programs.activeRun())!;
    return [for (var week = 1; week <= 3; week++) run.day(week, 'd1')];
  }

  Future<List<String>> names() async => [
    for (final day in await weeks()) day.name,
  ];

  Future<void> openProgramTab(WidgetTester tester) => openProgramPage(tester);

  /// Opens the editor of the day in week 2 from its row on the Program tab.
  Future<void> openDayOfWeekTwo(WidgetTester tester) async {
    await openProgramTab(tester);
    await tester.ensureVisible(find.text('Week 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit day').last);
    await tester.pumpAndSettle();
  }

  Future<void> openEditor(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Edit program'));
    await tester.pumpAndSettle();
  }

  /// Brings a part of the program editor's page into view; the page is
  /// the first list, the text fields above scroll on their own.
  Future<void> scrollTo(WidgetTester tester, String text) async {
    await scrollClear(
      tester,
      find.text(text),
      300,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
  }

  Future<void> rename(WidgetTester tester, String from, String to) async {
    await tester.enterText(find.widgetWithText(TextField, from), to);
    await tester.pump();
  }

  /// Saves the day; [reach] picks another answer than the one offered.
  Future<void> saveDay(WidgetTester tester, {String? reach}) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Which weeks is this change for?'), findsOneWidget);
    if (reach != null) {
      await tester.tap(find.text(reach));
      await tester.pump();
    }
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
  }

  testWidgets('a day is edited and saved from its week on', (tester) async {
    await pumpApp(tester, db);
    await openDayOfWeekTwo(tester);
    await rename(tester, 'Push', 'Chest');

    // One more set, and no effort target on the whole exercise.
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add set'));
    await tester.pump();
    await tester.tap(find.byTooltip('Effort target (RIR)').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('No RIR target'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text(unbroken('4 × 6-8')), findsOneWidget);

    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dip'));
    await tester.pumpAndSettle();
    expect(find.text(unbroken('3 × 8-12')), findsOneWidget);

    // Offered first while the program is followed: this week and later.
    await saveDay(tester);
    expect(await names(), ['Push', 'Chest', 'Chest']);
    final [first, second, third] = await weeks();
    expect(first.slots.single.sets, hasLength(3));
    expect(first.slots.single.sets.first.rir, 1);
    for (final day in [second, third]) {
      expect([for (final slot in day.slots) slot.exerciseId], ['press', 'dip']);
      expect(day.slots.first.sets, hasLength(4));
      expect(day.slots.first.sets.map((set) => set.rir), everyElement(isNull));
    }
    // Back on the Program tab with the new name.
    expect(find.text('Chest'), findsOneWidget);
  });

  testWidgets('an intensity set is added with its own fields', (tester) async {
    await pumpApp(tester, db);
    await openDayOfWeekTwo(tester);
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    await revealClear(tester, find.text('Myo-reps'));
    await tester.tap(find.text('Myo-reps'));
    await tester.pump();
    await revealClear(tester, find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await saveDay(tester, reach: 'Only week 2');
    final [first, second, third] = await weeks();
    final added = second.slots.single.sets.last;
    expect((added.type, added.allowExtraSets), (SetType.myoRep, true));
    expect(added.rir, isNull);
    for (final day in [first, third]) {
      expect(day.slots.single.sets, hasLength(3));
    }
  });

  testWidgets('a change can be for one week only', (tester) async {
    await pumpApp(tester, db);
    await openDayOfWeekTwo(tester);
    await rename(tester, 'Push', 'Chest');
    await saveDay(tester, reach: 'Only week 2');
    expect(await names(), ['Push', 'Chest', 'Push']);
  });

  testWidgets('a change can be for every week', (tester) async {
    await pumpApp(tester, db);
    await openDayOfWeekTwo(tester);
    await rename(tester, 'Push', 'Chest');
    await saveDay(tester, reach: 'Every week');
    expect(await names(), ['Chest', 'Chest', 'Chest']);
  });

  testWidgets('a removed exercise comes back with undo', (tester) async {
    await pumpApp(tester, db);
    await openDayOfWeekTwo(tester);
    await tester.drag(find.text('Bench Press'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('No exercises yet'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('No exercises yet'), findsNothing);
  });

  testWidgets('leaving with changes asks, and discarding stores nothing', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openDayOfWeekTwo(tester);
    await rename(tester, 'Push', 'Chest');

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Save your changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Chest'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Weeks'), findsOneWidget);
    expect(await names(), ['Push', 'Push', 'Push']);
  });

  testWidgets('saving from the question on leaving saves the day', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openDayOfWeekTwo(tester);
    await rename(tester, 'Push', 'Chest');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Save'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Which weeks is this change for?'), findsOneWidget);
  });

  testWidgets('a program is made from nothing and started', (tester) async {
    await pumpApp(tester, db);
    await openProgramTab(tester);
    await tester.tap(find.byIcon(Icons.folder_copy_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New program'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mine');
    await tester.pump();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    // Three days, all rest days so far, and nothing about weeks.
    expect(find.text('Edit program'), findsOneWidget);
    expect(find.text('Rest day'), findsNWidgets(3));
    expect(find.text('Weeks'), findsNothing);

    await tester.tap(find.text('Day 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dip'));
    await tester.pumpAndSettle();
    // Without weeks nothing asks how far the change reaches.
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Rest day'), findsNWidgets(2));

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this program'));
    await tester.pumpAndSettle();
    expect(find.text('Switch to Mine?'), findsOneWidget);
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();

    final run = (await programs.activeRun())!;
    expect(run.program.name, 'Mine');
    expect(run.program.weeks, isEmpty);
    expect([for (final day in run.program.days) day.slots.length], [1, 0, 0]);
    expect(run.program.days.first.slots.single.exerciseId, 'dip');
    // The Program tab lists its days and names no week.
    expect(find.text('Mine'), findsOneWidget);
    expect(find.text('Days'), findsOneWidget);
    expect(find.text('Week 1'), findsNothing);
  });

  testWidgets('a program is copied in the library', (tester) async {
    await pumpApp(tester, db);
    await openProgramTab(tester);
    await tester.tap(find.byIcon(Icons.folder_copy_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Program options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();
    expect(
      [for (final entry in await programs.library()) entry.program.name],
      ['Three', 'Three (copy)'],
    );
    expect(find.text('Three (copy)'), findsOneWidget);
  });

  testWidgets('the program is renamed, gets a week and is reset again', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openProgramTab(tester);
    await openEditor(tester);
    await rename(tester, 'Three', 'Four');
    await scrollTo(tester, 'Add week');
    await tester.tap(find.text('Add week'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    var run = (await programs.activeRun())!;
    expect((run.program.name, run.weekCount), ('Four', 4));

    // The version that was imported is still there to go back to.
    await openEditor(tester);
    await scrollTo(tester, 'Reset to the imported version');
    await tester.tap(find.text('Reset to the imported version'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    run = (await programs.activeRun())!;
    expect((run.program.name, run.weekCount), ('Three', 3));
  });

  testWidgets('a program tracks effort as the settings say until it is '
      'told otherwise', (tester) async {
    await pumpApp(tester, db);
    await openProgramTab(tester);
    await openEditor(tester);
    expect((await programs.activeRun())!.program.effort, isNull);
    await scrollTo(tester, 'Effort tracking (RIR/RPE)');
    await tester.tap(find.byKey(const Key('plan_effort_off')));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await programs.activeRun())!.program.effort, EffortTracking.off);
  });

  testWidgets('a day with logged workouts stays in the program', (
    tester,
  ) async {
    await WorkoutRepository(db).saveAll([
      Workout(
        id: 'w1',
        startedAt: DateTime.utc(2026, 1, 5, 10),
        completedAt: DateTime.utc(2026, 1, 5, 11),
        position: const ProgramPosition(
          programId: 't',
          cycle: 1,
          weekNumber: 1,
          dayId: 'd1',
        ),
      ),
    ]);
    await pumpApp(tester, db);
    await openProgramTab(tester);
    await openEditor(tester);
    await scrollTo(tester, 'Add day');
    // The program's settings follow the days: the day's options, above,
    // are brought back out from under the top bar.
    await tester.drag(find.byType(ListView).first, const Offset(0, 200));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Day options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove day'));
    await tester.pumpAndSettle();
    expect(find.textContaining('has workouts logged'), findsOneWidget);
    expect(find.text('Push'), findsOneWidget);
    expect(find.text('Discard'), findsNothing);
  });
}
