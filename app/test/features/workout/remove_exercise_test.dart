import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_session_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/workout_sheet/exercise_removal.dart';

import 'workout_harness.dart';

void main() {
  const noTimer = {AppPrefs.keyTimerEnabled: false};
  const remove = 'Remove from workout';

  testWidgets('a program exercise not started goes at once, with Undo', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);

    await h.openMenuOf('Plank', remove);
    // Nothing logged: nothing to ask.
    expect(find.text('Remove Plank?'), findsNothing);
    expect(h.card('Plank'), findsNothing);
    expect(find.text('Plank removed'), findsOneWidget);
    // Out of this workout only: stored with it, the program untouched.
    final workout = await h.workout();
    expect(isRemovedSlot(workout.slotPatches['s.plank']), isTrue);
    expect(workout.exercises.where((e) => e.isSkipped), isEmpty);
    final run = (await ProgramRepository(h.db).activeRun())!;
    expect(run.changes, isEmpty);
    expect(
      run.program.days.first.slots.map((slot) => slot.id),
      contains('s.plank'),
    );

    await h.tap(find.text('Undo'));
    expect(h.card('Plank'), findsOneWidget);
    expect((await h.workout()).slotPatches, isEmpty);
  });

  testWidgets('logged sets are named before they are discarded', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer);
    await h.logSet('working-0', load: '80', count: '8');
    await h.logSet('working-1', load: '80', count: '7');

    await h.openMenuOf('Bench press', remove);
    expect(find.text('Remove Bench press?'), findsOneWidget);
    expect(
      find.textContaining('2 logged sets will be discarded.'),
      findsOneWidget,
    );
    // Cancel keeps everything.
    await h.tap(find.text('Cancel'));
    expect(h.card('Bench press'), findsOneWidget);
    expect((await h.done('press')).sets, hasLength(2));

    await h.openMenuOf('Bench press', remove);
    await h.tap(find.text('Remove').last);
    expect(h.card('Bench press'), findsNothing);
    final workout = await h.workout();
    expect(workout.exercises, isEmpty);
    expect(isRemovedSlot(workout.slotPatches['s.press']), isTrue);

    // Undo brings the logged sets back too.
    await h.tap(find.text('Undo'));
    expect(h.card('Bench press'), findsOneWidget);
    final back = await h.done('press');
    expect([for (final set in back.sets) set.reps], [8, 7]);
  });

  testWidgets('an exercise added to a program workout can be removed', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: noTimer,
      seed: (id) =>
          WorkoutSessionRepository(h.db)
              .addExercise(id, exerciseId: 'dip', setCount: 2),
    );
    expect(h.card('Dip'), findsOneWidget);

    await h.openMenuOf('Dip', remove);
    expect(h.card('Dip'), findsNothing);
    final workout = await h.workout();
    expect(workout.exercises, isEmpty);
    expect(workout.slotPatches, isEmpty);
  });

  testWidgets('a free workout loses the exercise from its own plan', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: noTimer, free: ['curl', 'dip']);
    await h.logSet('working-0', load: '12', count: '10');

    await h.openMenuOf('Curl', remove);
    expect(
      find.textContaining('1 logged set will be discarded.'),
      findsOneWidget,
    );
    await h.tap(find.text('Remove').last);
    expect(h.card('Curl'), findsNothing);
    var workout = await h.workout();
    expect(workout.plan!.slots.map((slot) => slot.exerciseId), ['dip']);
    expect(workout.exercises, isEmpty);

    await h.tap(find.text('Undo'));
    workout = await h.workout();
    expect(workout.plan!.slots.map((slot) => slot.exerciseId), ['curl', 'dip']);
    expect((await h.done('curl')).sets.single.reps, 10);
  });
}
