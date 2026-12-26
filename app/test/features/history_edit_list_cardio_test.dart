import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/features/workout/choice_field.dart';

import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/under_bars.dart';

final _start = DateTime(2026, 11, 30, 12);

/// A free workout of yesterday-ish: band pull-ups picked from a list and
/// a treadmill run that carries its incline and heart rate.
Workout _past() => Workout(
  id: 'past',
  startedAt: _start,
  completedAt: _start.add(const Duration(minutes: 42)),
  plan: Routine(
    id: 'free',
    name: '',
    slots: [
      Slot(
        id: 's.band',
        exerciseId: 'band',
        inputMode: SetInputMode.choice,
        choices: ChoiceScale.fromJson({
          'laterIs': 'easier',
          'values': [
            {'label': 'Yellow'},
            {'label': 'Green'},
            {'label': 'Blue'},
          ],
        }),
        sets: [PlannedSet(reps: RepTarget.range(6, 10))],
      ),
      const Slot(
        id: 's.run',
        exerciseId: 'run',
        inputMode: SetInputMode.distance,
        sets: [PlannedSet(seconds: 1800)],
      ),
    ],
  ),
  exercises: [
    WorkoutExercise(
      exerciseId: 'band',
      slotId: 's.band',
      sets: [
        LoggedSet(
          type: SetType.working,
          index: 0,
          loggedAt: _start.add(const Duration(minutes: 5)),
          weightText: 'Blue',
          reps: 8,
        ),
      ],
    ),
    WorkoutExercise(
      exerciseId: 'run',
      slotId: 's.run',
      sets: [
        LoggedSet(
          type: SetType.working,
          index: 0,
          loggedAt: _start.add(const Duration(minutes: 40)),
          seconds: 1800,
          meters: 5000,
          cardio: const CardioMetrics(incline: 2, heartRate: 150),
        ),
      ],
    ),
  ],
);

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await ExerciseRepository(db).saveAll(const [
      Exercise(id: 'band', name: 'Band Pull-up', primaryMuscles: ['Lats']),
      Exercise(
        id: 'run',
        name: 'Treadmill Run',
        primaryMuscles: ['Cardio'],
        inputMode: SetInputMode.distance,
      ),
    ]);
    await WorkoutRepository(db).saveAll([_past()]);
  });
  tearDown(() => db.close());

  testWidgets('a past list-mode set and a run are corrected in place', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.text('42 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit workout'));
    await tester.pumpAndSettle();

    Finder card(String name) => find.ancestor(
      of: find.text(name),
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'ExerciseCard',
      ),
    );

    // The band: the logged value shows in the list field, another is
    // picked.
    final choice = find.descendant(
      of: card('Band Pull-up'),
      matching: find.byType(ChoiceField),
    );
    bool isOpen(String name) => find
        .descendant(
          of: card(name),
          matching: find.byKey(const ValueKey('logged_set_line')),
        )
        .evaluate()
        .isNotEmpty;
    if (choice.evaluate().isEmpty && !isOpen('Band Pull-up')) {
      await tester.tap(find.text('Band Pull-up'));
      await tester.pumpAndSettle();
    }
    // Logged sets are folded to a line; a tap opens the fields.
    Future<void> unfold(String name) async {
      final line = find.descendant(
        of: card(name),
        matching: find.byKey(const ValueKey('logged_set_line')),
      );
      if (line.evaluate().isEmpty) return;
      await revealClear(tester, line.first);
      await tester.pumpAndSettle();
      await tester.tap(line.first);
      await tester.pumpAndSettle();
    }

    await unfold('Band Pull-up');
    expect(
      find.descendant(of: choice, matching: find.text('Blue')),
      findsOneWidget,
    );
    await tester.tap(choice);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Green').last);
    await tester.pumpAndSettle();
    // The run: its distance is corrected.
    final runCard = card('Treadmill Run');
    await revealClear(tester, runCard.first);
    await tester.pumpAndSettle();
    var distance = find.descendant(
      of: runCard,
      matching: find.byKey(const ValueKey('distance')),
    );
    if (distance.evaluate().isEmpty && !isOpen('Treadmill Run')) {
      await tester.tap(find.text('Treadmill Run'));
      await tester.pumpAndSettle();
    }
    await unfold('Treadmill Run');
    distance = find.descendant(
      of: runCard,
      matching: find.byKey(const ValueKey('distance')),
    );
    await revealClear(tester, distance);
    await tester.enterText(distance, '5.5');
    await tester.pumpAndSettle();

    final after = (await WorkoutRepository(db).find('past'))!;
    expect(after.completedAt!.isAtSameMomentAs(_past().completedAt!), isTrue);
    LoggedSet setOf(String id) =>
        after.exercises.firstWhere((e) => e.exerciseId == id).sets.single;
    expect((setOf('band').weightText, setOf('band').reps), ('Green', 8));
    final run = setOf('run');
    expect((run.seconds, run.meters), (1800, 5500));
    expect(run.cardio?.incline, 2);
    expect(run.cardio?.heartRate, 150);
    await closeApp(tester);
  });
}
