import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/choice_field.dart';

import 'workout_harness.dart';

/// Pull-ups on assistance bands: a stronger band is easier.
final bandProgram = Program.fromJson({
  'id': 'p',
  'name': 'Bands',
  'exercises': [
    {'id': 'pullup', 'name': 'Pull-up'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Pull',
      'slots': [
        {
          'id': 's.pullup',
          'exercise': 'pullup',
          'input': 'choice',
          'choices': {
            'laterIs': 'easier',
            'values': [
              {'label': 'Yellow', 'color': '#F9D648'},
              {'label': 'Green', 'color': '#3E9B4F'},
              {'label': 'Blue', 'color': '#3C6FD1'},
            ],
          },
          'sets': [
            {'reps': '6-10'},
            {'reps': '6-10'},
          ],
        },
      ],
    },
  ],
  'weeks': [<String, Object?>{}],
});

/// Last time: 10 reps on Blue, the top of the range, then 8 on Blue.
Future<void> _lastTime(WorkoutHarness h) => h.workouts.saveAll([
  Workout(
    id: 'before',
    startedAt: WorkoutHarness.start.subtract(const Duration(days: 3)),
    completedAt: WorkoutHarness.start.subtract(const Duration(days: 3)),
    position: const ProgramPosition(
      programId: 'p',
      cycle: 1,
      weekNumber: 1,
      dayId: 'd1',
    ),
    exercises: [
      WorkoutExercise(
        exerciseId: 'pullup',
        slotId: 's.pullup',
        sets: [
          for (final (index, reps) in [10, 8].indexed)
            LoggedSet(
              type: SetType.working,
              index: index,
              loggedAt: WorkoutHarness.start,
              weightText: 'Blue',
              reps: reps,
            ),
        ],
      ),
    ],
  ),
]);

void main() {
  const prefs = {AppPrefs.keyTimerEnabled: false};

  Finder choiceOf(WorkoutHarness h, String rowId) =>
      find.descendant(of: h.row(rowId), matching: find.byType(ChoiceField));

  testWidgets('a value is picked from the list, reps are typed', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: bandProgram);
    await h.open(prefs: prefs);

    // Nothing logged before: no number field for the load, one for reps.
    expect(
      find.descendant(of: h.row('working-0'), matching: find.byType(TextField)),
      findsNWidgets(1),
    );
    await h.tap(choiceOf(h, 'working-0'));
    expect(find.text('Pick a value'), findsOneWidget);
    await h.tap(find.text('Green').last);
    await tester.enterText(h.fieldOf('working-0', 0), '7');
    await h.tap(h.tickOf('working-0'));

    final set = (await h.done('pullup')).sets.single;
    expect((set.weightText, set.reps, set.weight), ('Green', 7, null));
  });

  testWidgets('last time shows greyed and a tick takes it; the tip goes '
      'one band harder', (tester) async {
    final h = WorkoutHarness(tester, program: bandProgram);
    await h.open(prefs: prefs, seed: (_) => _lastTime(h));

    expect(
      find.descendant(
        of: choiceOf(h, 'working-0'),
        matching: find.text('Blue'),
      ),
      findsOneWidget,
    );
    // 10 at Blue reached the top of 6-10: one band thinner is Green.
    expect(find.text('10 reps at Blue last time: try Green'), findsOneWidget);
    expect(find.textContaining('last time: try'), findsOneWidget);

    await h.tap(h.tickOf('working-1'));
    final set = (await h.done('pullup')).sets.single;
    expect((set.weightText, set.reps), ('Blue', 8));

    await h.tap(find.text('10 reps at Blue last time: try Green'));
    expect(
      find.descendant(
        of: choiceOf(h, 'working-0'),
        matching: find.text('Green'),
      ),
      findsOneWidget,
    );
  });
}
