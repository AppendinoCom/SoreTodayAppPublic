import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/exercise_card_thumb.dart';
import 'package:soretoday/features/workout/set_row.dart';
import 'package:soretoday/features/workout/workout_widgets.dart';

import 'workout_harness.dart';

const _noTimer = {AppPrefs.keyTimerEnabled: false};

/// The size of an iPhone 13 mini.
const _mini = Size(375, 812);

const _plain = <String, Object?>{};

/// A long day: long names, warm-ups, a technique, a superset, a hold and
/// a run, as one workout to scroll through on a small phone.
final _longProgram = Program.fromJson({
  'id': 'long',
  'name': 'Long program',
  'techniques': [
    {'id': 'myo', 'name': 'Myo-reps with a very long technique name'},
  ],
  'exercises': [
    {
      'id': 'squat',
      'name': 'High-bar back squat with a pause at the bottom of every rep',
      'video': 'https://youtu.be/dQw4w9WgXcQ',
      'note':
          'Brace before every rep, sit between the heels, keep the chest '
          'up and drive the knees out over the toes all the way down.',
    },
    {'id': 'raise', 'name': 'Single-arm cable lateral raise, lean-away'},
    {'id': 'curl', 'name': 'Incline dumbbell curl'},
    {'id': 'pushdown', 'name': 'Overhead rope triceps extension'},
    {'id': 'plank', 'name': 'Weighted plank'},
    {'id': 'row', 'name': 'Rowing machine', 'input': 'distance'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Legs and arms',
      'slots': [
        {
          'id': 's.squat',
          'exercise': 'squat',
          'restNote': '3-5 min between sets, longer if needed',
          'warmups': [_plain, _plain],
          'sets': [
            {'reps': '4-6', 'rir': 1},
            {'reps': '4-6', 'rir': 1},
            {'reps': '6-8', 'rir': 2},
          ],
        },
        {
          'id': 's.raise',
          'exercise': 'raise',
          'technique': 'myo',
          'sets': [
            {'reps': '12-15', 'rir': 0},
          ],
          'extensions': [
            {'type': 'myoRep', 'allowExtraSets': true},
            {'type': 'myoRep'},
          ],
        },
        {
          'id': 's.curl',
          'exercise': 'curl',
          'superset': 'A',
          'sets': [_plain, _plain],
        },
        {
          'id': 's.pushdown',
          'exercise': 'pushdown',
          'superset': 'A',
          'sets': [_plain, _plain],
        },
        {
          'id': 's.plank',
          'exercise': 'plank',
          'input': 'time',
          'sets': [_plain],
        },
        {
          'id': 's.row',
          'exercise': 'row',
          'input': 'distance',
          'sets': [
            {'seconds': 1200, 'meters': 5000},
          ],
        },
      ],
    },
  ],
});

void main() {
  testWidgets('a closed card is a line: picture, name, plan, sets, menu', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer);
    final fly = h.card('Cable fly');

    expect(
      find.descendant(of: fly, matching: find.byType(ExerciseCardThumb)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: fly, matching: find.text('DROP SET')),
      findsOneWidget,
    );
    expect(find.descendant(of: fly, matching: find.text('0/4')), findsOne);
    expect(
      find.descendant(of: fly, matching: find.byTooltip('Exercise actions')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: fly, matching: find.byType(SetRow)),
      findsNothing,
    );
    // A closed card is far shorter than the open one.
    expect(
      tester.getSize(fly).height,
      lessThan(tester.getSize(h.card('Bench press')).height / 3),
    );
    expect(tester.getSize(fly).height, lessThan(100));
  });

  testWidgets('the open card has no pills; the set at hand stands out', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer);

    // Technique, notes and alternatives moved to the menu.
    expect(find.text('Alternatives'), findsNothing);
    expect(find.text('Notes'), findsNothing);
    expect(find.text('Rest 2-3 min'), findsNothing);
    // Only the steps after the sets: rest, and skip the exercise.
    expect(find.byType(ActionPill), findsNWidgets(2));
    expect(find.text('First time on this exercise'), findsOneWidget);

    Finder current(String rowId) => find.descendant(
      of: h.row(rowId),
      matching: find.byKey(const ValueKey('current_set')),
    );
    expect(current('warmup-0'), findsOneWidget);
    expect(find.byKey(const ValueKey('current_set')), findsOneWidget);

    await h.logSet('warmup-0', load: '40', count: '10');
    expect(current('warmup-0'), findsNothing);
    expect(current('working-0'), findsOneWidget);
  });

  testWidgets('a logged set folds to a line and opens again on a tap', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer);
    Finder fields(String rowId) =>
        find.descendant(of: h.row(rowId), matching: find.byType(TextField));

    await h.logSet('working-0', load: '80', count: '8');
    expect(h.loggedLineOf('working-0'), findsOneWidget);
    expect(fields('working-0'), findsNothing);
    // No RIR was logged, so the line names none.
    expect(find.text('80 kg × 8'), findsOneWidget);

    await h.expand('working-0');
    expect(h.loggedLineOf('working-0'), findsNothing);
    expect(fields('working-0'), findsNWidgets(3));
    await tester.enterText(h.fieldOf('working-0', 2), '2');
    await tester.pumpAndSettle();
    expect((await h.done('press')).sets.single.rir, 2);

    // A tap on the tag folds it again, now with its RIR.
    await h.tap(
      find.descendant(of: h.row('working-0'), matching: find.text('1')),
    );
    expect(find.text('80 kg × 8 · RIR 2'), findsOneWidget);

    // The line's tick takes the set back; the fields keep what they had.
    await h.tap(
      find.descendant(
        of: h.loggedLineOf('working-0'),
        matching: find.byTooltip('Take set back'),
      ),
    );
    expect((await h.workout()).exercises, isEmpty);
    expect(h.loggedLineOf('working-0'), findsNothing);
    expect(
      tester.widget<TextField>(h.fieldOf('working-0', 0)).controller!.text,
      '80',
    );
  });

  testWidgets('a warm-up folds without the RIR it was logged with', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    LoggedSet old(SetType type) => LoggedSet(
      type: type,
      index: 0,
      loggedAt: WorkoutHarness.start,
      weight: 20,
      reps: 12,
      rir: 2,
    );
    await h.open(
      prefs: _noTimer,
      seed: (workoutId) async {
        for (final type in [SetType.warmup, SetType.working]) {
          await h.workouts.logSet(
            workoutId,
            exerciseId: 'press',
            slotId: 's.press',
            set: old(type),
          );
        }
      },
    );
    expect(
      find.descendant(
        of: h.loggedLineOf('warmup-0'),
        matching: find.text('20 kg × 12'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: h.loggedLineOf('working-0'),
        matching: find.text('20 kg × 12 · RIR 2'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the menu holds what the pills did', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer);
    Future<void> openMenu(String name) => h.tap(
      find.descendant(
        of: h.card(name),
        matching: find.byTooltip('Exercise actions'),
      ),
    );
    Future<void> close() async {
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
    }

    await openMenu('Bench press');
    for (final item in ['Swap', 'Add note', 'Rest 2-3 min', 'Video']) {
      expect(find.text(item), findsOneWidget, reason: item);
    }
    // No notes yet: nothing to list.
    expect(find.textContaining('Notes'), findsNothing);
    await close();

    await openMenu('Cable fly');
    expect(find.text('Drop set'), findsOneWidget);
    await close();
  });

  for (final brightness in Brightness.values) {
    testWidgets('a long workout fits a small phone ($brightness)', (
      tester,
    ) async {
      final h = WorkoutHarness(tester, program: _longProgram);
      await h.open(prefs: _noTimer, brightness: brightness, size: _mini);
      await _walkThrough(tester, h);
    });
  }

  testWidgets('a long workout fits a small phone with large text', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _longProgram);
    await h.open(prefs: _noTimer, size: _mini, textScale: 1.3);
    await _walkThrough(tester, h);
  });
}

/// Opens every card of the long day in turn, logs a set of the first and
/// scrolls to the end; any overflow fails the test.
Future<void> _walkThrough(WidgetTester tester, WorkoutHarness h) async {
  await h.logSet('working-0', load: '100', count: '5');
  expect(h.loggedLineOf('working-0'), findsOneWidget);
  for (final name in [
    'Single-arm cable lateral raise, lean-away',
    'Incline dumbbell curl',
    'Overhead rope triceps extension',
    'Weighted plank',
    'Rowing machine',
  ]) {
    await h.tap(find.text(name));
    expect(tester.takeException(), isNull, reason: name);
  }
  final list = find.byType(Scrollable).first;
  for (var i = 0; i < 12; i++) {
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  expect(tester.takeException(), isNull);
}
