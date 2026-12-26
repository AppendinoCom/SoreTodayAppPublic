import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/features/program/program.dart';

import '../support/app_harness.dart';
import '../support/free_app.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/workouts_nav.dart';

const _set = PlannedSet(reps: RepTarget.range(6, 8), restSeconds: 120);

void main() {
  late AppDatabase db;

  tearDown(() => db.close());

  /// Picks [option] in the rule sheet opened by tapping [tile].
  Future<void> pickRule(WidgetTester tester, String tile, String option) async {
    await tapOn(tester, find.text(tile));
    expect(find.text('Progression rule'), findsOneWidget);
    await tapOn(tester, find.text(option).last);
  }

  testWidgets('a routine gets a rule and one exercise its own', (tester) async {
    db = testDatabase();
    await seedTraining(db);
    await saveRoutine(db, upperRoutine);
    await pumpFreeApp(tester, db);
    await openRoutinesPage(tester);
    await tapOn(
      tester,
      find.descendant(
        of: find.widgetWithText(RoutineCard, 'Upper'),
        matching: find.byTooltip('Routine options'),
      ),
    );
    await tapOn(tester, find.text('Edit').last);

    // Each rule says in one line what it does.
    await tapOn(tester, find.text('Classic tips'));
    expect(
      find.text('All sets hit the target: one step heavier next time.'),
      findsOneWidget,
    );
    await tapOn(tester, find.text('Linear').last);
    expect(find.text('Linear'), findsOneWidget);

    // The exercise follows the routine until it gets a rule of its own.
    await tapOn(tester, find.text('Bench Press'));
    expect(find.text('Like the routine: Linear'), findsOneWidget);
    await pickRule(tester, 'Like the routine: Linear', 'Greyskull LP');
    // The sheet and the exercise tile behind it both name the new rule.
    expect(find.text('Like the routine: Linear'), findsNothing);
    expect(find.text('Greyskull LP'), findsWidgets);
    await tapOn(tester, find.text('Done'));
    // The tile of the exercise shows its own rule.
    expect(find.text('Greyskull LP'), findsOneWidget);
    await tapOn(tester, find.text('Save'));

    final saved = (await RoutineRepository(db).find('r.upper'))!;
    expect(saved.progression, ProgressionRule.linear);
    expect(saved.slots.first.progression, ProgressionRule.greyskull);
    expect(saved.slots.last.progression, isNull);
    await closeApp(tester);
  });

  testWidgets('a program day gets a rule for every week', (tester) async {
    db = testDatabase();
    await ExerciseRepository(db).saveAll(const [
      Exercise(id: 'press', name: 'Bench Press', primaryMuscles: ['Chest']),
    ]);
    final programs = ProgramRepository(db);
    await programs.save(
      const Program(
        id: 't',
        name: 'Two',
        days: [
          Routine(
            id: 'd1',
            name: 'Push',
            slots: [
              Slot(id: 'press', exerciseId: 'press', sets: [_set, _set]),
            ],
          ),
        ],
        weeks: [ProgramWeek(), ProgramWeek()],
      ),
    );
    await programs.switchTo('t', at: testNow);
    await pumpApp(tester, db);
    await openProgramPage(tester);
    await tester.ensureVisible(find.text('Week 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week 2'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Edit day').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit day').last);
    await tester.pumpAndSettle();

    await pickRule(tester, 'Classic tips', 'Double progression');
    await tapOn(tester, find.text('Bench Press'));
    expect(find.text('Like the day: Double progression'), findsOneWidget);
    await tapOn(tester, find.text('Done'));

    await tapOn(tester, find.text('Save'));
    await tapOn(tester, find.text('Only week 2'));
    await tapOn(tester, find.text('Save').last);
    final run = (await programs.activeRun())!;
    for (final week in [1, 2]) {
      expect(
        run.day(week, 'd1').progression,
        ProgressionRule.doubleProgression,
      );
    }
  });
}
