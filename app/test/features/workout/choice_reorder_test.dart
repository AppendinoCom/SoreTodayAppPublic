import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/choice_field.dart';

import 'workout_harness.dart';
import '../../support/under_bars.dart';

/// Band pull-ups logged from a list, then curls logged as weight.
final _program = Program.fromJson({
  'id': 'p',
  'name': 'Bands',
  'exercises': [
    {'id': 'pullup', 'name': 'Pull-up'},
    {'id': 'curl', 'name': 'Curl'},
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
              {'label': 'Yellow'},
              {'label': 'Green'},
              {'label': 'Blue'},
            ],
          },
          'sets': [
            {'reps': '6-10'},
          ],
        },
        {
          'id': 's.curl',
          'exercise': 'curl',
          'sets': [
            {'reps': '8-12'},
          ],
        },
      ],
    },
  ],
  'weeks': [<String, Object?>{}],
});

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
          LoggedSet(
            type: SetType.working,
            index: 0,
            loggedAt: WorkoutHarness.start,
            weightText: 'Blue',
            reps: 8,
          ),
        ],
      ),
    ],
  ),
]);

Finder _inCard(WorkoutHarness h, String name, Finder matching) =>
    find.descendant(of: h.card(name), matching: matching);

Future<void> _dragBelow(WidgetTester tester, String name, String target) async {
  final sheet = find.byType(ReorderableListView);
  Finder text(String t) => find.descendant(of: sheet, matching: find.text(t));
  final handle = find
      .descendant(
        of: find.ancestor(of: text(name), matching: find.byType(Row)),
        matching: find.byIcon(Icons.drag_indicator_rounded),
      )
      .first;
  final from = tester.getCenter(handle);
  final to =
      tester
          .getRect(
            find
                .ancestor(of: text(target), matching: find.byType(Material))
                .first,
          )
          .bottom -
      4;
  final gesture = await tester.startGesture(
    from,
    kind: PointerDeviceKind.touch,
  );
  await tester.pump(kPressTimeout);
  for (var i = 1; i <= 12; i++) {
    await gesture.moveTo(Offset(from.dx, from.dy + (to - from.dy) * i / 12));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a list-mode exercise keeps its last value and logs after a '
      'reorder', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(
      prefs: const {AppPrefs.keyTimerEnabled: false},
      seed: (_) => _lastTime(h),
    );

    await h.tap(find.byTooltip('Workout actions'));
    await h.tap(find.text('Reorder exercises'));
    await _dragBelow(tester, 'Pull-up', 'Curl');
    await h.tap(find.text('Done'));

    expect(
      tester.getTopLeft(h.card('Curl')).dy,
      lessThan(tester.getTopLeft(h.card('Pull-up')).dy),
    );
    // Curl is first now, so it is the open card; Pull-up opens on a tap.
    await revealClear(tester, h.card('Pull-up'));
    await h.tap(_inCard(h, 'Pull-up', find.text('Pull-up')));
    final choice = _inCard(h, 'Pull-up', find.byType(ChoiceField));
    await revealClear(tester, choice);
    expect(
      find.descendant(of: choice, matching: find.text('Blue')),
      findsOneWidget,
    );

    await h.tap(choice);
    await h.tap(find.text('Green').last);
    final row = _inCard(h, 'Pull-up', find.byKey(const ValueKey('working-0')));
    await tester.enterText(
      find.descendant(of: row, matching: find.byType(TextField)).first,
      '9',
    );
    await h.tap(
      find.descendant(of: row, matching: find.byIcon(Icons.check_rounded)),
    );

    final set = (await h.done('pullup')).sets.single;
    expect((set.weightText, set.reps), ('Green', 9));
    expect((await h.workout()).exerciseOrder, ['s.curl', 's.pullup']);
  });
}
