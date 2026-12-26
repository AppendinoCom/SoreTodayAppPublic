import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/exercise_card.dart';

import '../../support/workout_builders.dart';
import 'workout_harness.dart';

const _plain = <String, Object?>{};

/// A push day whose first two exercises share the cables, with exercises
/// for the same muscles on other equipment.
final _program = Program.fromJson({
  'id': 'p',
  'name': 'Push',
  'exercises': [
    {
      'id': 'press',
      'name': 'Machine Shoulder Press',
      'muscles': ['Front Delts'],
      'equipment': ['machine'],
      'subs': ['machine-2', 'cable-press'],
    },
    {
      'id': 'machine-2',
      'name': 'Seated Machine Shoulder Press',
      'muscles': ['Front Delts'],
      'equipment': ['machine'],
    },
    {
      'id': 'cable-press',
      'name': 'Cable Shoulder Press',
      'muscles': ['Front Delts'],
      'equipment': ['cable'],
    },
    {
      'id': 'db-press',
      'name': 'Dumbbell Seated Shoulder Press',
      'muscles': ['Front Delts'],
      'equipment': ['dumbbell'],
    },
    {
      'id': 'press-2',
      'name': 'Machine Shoulder Press (Heavy)',
      'muscles': ['Front Delts'],
      'equipment': ['machine'],
    },
    {
      'id': 'pushdown',
      'name': 'Cable Pushdown',
      'muscles': ['Triceps'],
      'equipment': ['cable'],
    },
    {
      'id': 'push-up',
      'name': 'Push-Up',
      'muscles': ['Chest'],
      'equipment': ['bodyweight'],
    },
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Push',
      'slots': [
        {
          'id': 's.press',
          'exercise': 'press',
          'sets': [_plain, _plain, _plain],
        },
        {
          'id': 's.press-2',
          'exercise': 'press-2',
          'sets': [_plain],
        },
        {
          'id': 's.pushdown',
          'exercise': 'pushdown',
          'sets': [_plain],
        },
        {
          'id': 's.push-up',
          'exercise': 'push-up',
          'sets': [_plain],
        },
      ],
    },
  ],
  'weeks': [_plain],
});

void main() {
  const noTimer = {AppPrefs.keyTimerEnabled: false};
  const taken = 'Equipment taken';
  const press = 'Machine Shoulder Press';
  const pushdown = 'Cable Pushdown';
  const dumbbells = 'Dumbbell Seated Shoulder Press';

  Finder choice(String id) => find.byKey(Key('taken_$id'));

  /// The names on the cards, top to bottom.
  List<String> order(WidgetTester tester) => [
    for (final card in tester.widgetList<ExerciseCard>(
      find.byType(ExerciseCard),
    ))
      card.view.exercises[card.sheet.exerciseId]!.name,
  ];

  testWidgets('offers other equipment only, the plan’s choice first', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(
      prefs: noTimer,
      seed: (_) => WorkoutRepository(h.db).saveAll([
        workoutOn(WorkoutHarness.start.subtract(const Duration(days: 7)), {
          'db-press': [loggedSet(20, 10), loggedSet(22, 9)],
        }, id: 'before'),
      ]),
    );
    await h.openMenuOf(press, taken);

    expect(find.text('Shoulder press taken'), findsOneWidget);
    expect(find.text('$press · 3 sets to do'), findsOneWidget);
    // Neither the plan's other machine nor the exercise the day has anyway.
    expect(choice('machine-2'), findsNothing);
    expect(choice('press-2'), findsNothing);
    expect(
      tester.getTopLeft(choice('cable-press')).dy,
      lessThan(tester.getTopLeft(choice('db-press')).dy),
    );
    expect(find.text('Cable · not done yet'), findsOneWidget);
    expect(find.text('Dumbbells, bench · last time 22 kg × 9'), findsOneWidget);
    // The heavy press waits for the same machine: the cables go first.
    expect(find.text('Do $pushdown first'), findsOneWidget);
  });

  testWidgets('a tap swaps for this workout, and Undo goes back', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: noTimer);
    await h.openMenuOf(press, taken);
    await h.tap(choice('db-press'));

    expect(h.card(press), findsNothing);
    expect(h.card(dumbbells), findsOneWidget);
    expect(find.text('Swapped for this workout'), findsOneWidget);
    final run = (await ProgramRepository(h.db).activeRun())!;
    expect(run.changes, isEmpty);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(h.card(press), findsOneWidget);
    expect(h.card(dumbbells), findsNothing);
    expect((await h.workout()).exercises, isEmpty);
  });

  testWidgets('in the middle of an exercise only the rest is asked for', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: noTimer);
    await h.logSet('working-0', load: '40', count: '11');
    await h.openMenuOf(press, taken);
    expect(find.text('$press · 2 sets to do'), findsOneWidget);
    await h.tap(choice('db-press'));

    expect(h.rowLabels, ['1', '2']);
    // The set done on the machine stays with the machine.
    expect((await h.done('press')).sets.single.reps, 11);
    expect(h.card(press), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(h.card(dumbbells), findsNothing);
    final back = await h.done('press');
    expect(back.sets.single.reps, 11);
    expect(back.removedSets, isEmpty);
  });

  testWidgets('Undo after a set on the new exercise keeps that set', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: noTimer);
    await h.openMenuOf(press, taken);
    await h.tap(choice('db-press'));
    final undo = tester.widget<TextButton>(
      find.ancestor(of: find.text('Undo'), matching: find.byType(TextButton)),
    );
    await h.logSet('working-0', load: '22', count: '9');
    undo.onPressed!();
    await tester.pumpAndSettle();

    expect((await h.done('db-press')).sets.single.reps, 9);
    expect((await h.done('press')).removedSets, {
      SetType.working: [0],
    });
    expect(h.card(press), findsOneWidget);
  });

  testWidgets('the next exercise first, then back to the one put off', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: noTimer);
    final before = order(tester);
    await h.openMenuOf(press, taken);
    await h.tap(find.byKey(const Key('taken_later')));

    expect(order(tester).take(3), [
      'Machine Shoulder Press (Heavy)',
      pushdown,
      press,
    ]);
    expect(find.text('$press comes after $pushdown'), findsOneWidget);
    // Nothing was removed, so no bin beside it.
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    // Its set done, the exercise put off opens by itself.
    await h.logSet('working-0', load: '30', count: '12');
    expect(h.rowLabels, ['1', '2', '3']);
    expect((await h.done('pushdown')).sets, hasLength(1));

    // A second time around, from the start order.
    await h.openMenuOf(press, taken);
    await h.tap(find.byKey(const Key('taken_later')));
    expect(order(tester).last, press);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(order(tester)[2], press);
    expect(before.first, press);
  });

  testWidgets('Undo of putting off leaves no order of its own', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: noTimer);
    final before = order(tester);
    await h.openMenuOf(press, taken);
    await h.tap(find.byKey(const Key('taken_later')));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(order(tester), before);
    expect((await h.workout()).exerciseOrder, isNull);
  });

  testWidgets('a free workout swaps in its own plan and back', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: noTimer, free: ['press', 'pushdown']);
    await h.openMenuOf(press, taken);
    await h.tap(choice('db-press'));
    var plan = (await h.workout()).plan!;
    expect(plan.slots.map((slot) => slot.exerciseId), ['db-press', 'pushdown']);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    plan = (await h.workout()).plan!;
    expect(plan.slots.map((slot) => slot.exerciseId), ['press', 'pushdown']);
    expect(h.card(press), findsOneWidget);

    await h.openMenuOf(press, taken);
    await h.tap(find.byKey(const Key('taken_later')));
    plan = (await h.workout()).plan!;
    expect(plan.slots.map((slot) => slot.exerciseId), ['pushdown', 'press']);
  });

  testWidgets('is not offered where nothing can be taken', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: noTimer);
    await h.tap(
      find.descendant(
        of: h.card('Push-Up'),
        matching: find.byTooltip('Exercise actions'),
      ),
    );
    expect(find.text('Swap'), findsWidgets);
    expect(find.text(taken), findsNothing);
  });

  testWidgets('the last exercise left has nothing to do first', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: noTimer, free: ['press']);
    await h.openMenuOf(press, taken);
    expect(find.byKey(const Key('taken_later')), findsNothing);
    expect(find.text('Something else now'), findsOneWidget);
  });
}
