import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import 'workout_harness.dart';

/// A day with one bodyweight exercise and one loaded one.
final _program = Program.fromJson({
  'id': 'bw',
  'name': 'Bodyweight',
  'exercises': [
    {
      'id': 'pullup',
      'name': 'Pull-Up',
      'equipment': ['bodyweight', 'pull-up-bar'],
    },
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Pull',
      'slots': [
        {
          'id': 's.pullup',
          'exercise': 'pullup',
          'sets': [
            {'reps': '8-12'},
            {'reps': '8-12'},
          ],
        },
      ],
    },
  ],
  'weeks': [<String, Object?>{}],
});

Future<void> _seedLastTime(WorkoutHarness h) {
  final at = WorkoutHarness.start.subtract(const Duration(days: 3, hours: 1));
  LoggedSet set(int index, int reps) =>
      LoggedSet(type: SetType.working, index: index, loggedAt: at, reps: reps);
  return h.workouts.saveAll([
    Workout(
      id: 'earlier',
      startedAt: at,
      completedAt: at.add(const Duration(hours: 1)),
      exercises: [
        WorkoutExercise(
          exerciseId: 'pullup',
          slotId: 's.pullup',
          sets: [set(0, 10), set(1, 9)],
        ),
      ],
    ),
  ]);
}

String? _hint(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).decoration?.hintText;

void main() {
  testWidgets('a bodyweight exercise asks for added weight, counts a set '
      'without one and aims for more reps', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(
      prefs: {AppPrefs.keyTimerEnabled: false},
      seed: (_) => _seedLastTime(h),
    );

    // The weight column is added weight; an empty field reads bodyweight.
    expect(find.text('+KG'), findsOneWidget);
    expect(find.text('KG'), findsNothing);
    expect(_hint(tester, h.fieldOf('working-0', 0)), 'BW');
    // Last time, without weight, and one rep more as the tip.
    expect(find.text('BW × 10'), findsOneWidget);
    expect(find.text('11 reps'), findsOneWidget);
    expect(find.text('more than 10 reps'), findsOneWidget);

    await h.logSet('working-0', count: '11');
    final set = (await h.done('pullup')).sets.single;
    expect((set.weight, set.reps), (null, 11));
    expect(find.text('BW × 11'), findsOneWidget);

    // Added weight shows as such.
    await h.logSet('working-1', load: '5', count: '8');
    expect(find.text('BW +5 kg × 8'), findsOneWidget);
  });
}
