import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/workout/logged_set_line.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import 'workout_harness.dart';

final _program = Program.fromJson({
  'id': 'p',
  'name': 'Press',
  'exercises': [
    {
      'id': 'press',
      'name': 'Overhead Press',
      'equipment': ['barbell'],
    },
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Press day',
      'slots': [
        {
          'id': 's.press',
          'exercise': 'press',
          'sets': [
            {'reps': '5'},
            {'reps': '5'},
          ],
        },
      ],
    },
  ],
  'weeks': [<String, Object?>{}],
});

Future<void> _seedBest(WorkoutHarness h) {
  final at = WorkoutHarness.start.subtract(const Duration(days: 3));
  return h.workouts.saveAll([
    Workout(
      id: 'earlier',
      startedAt: at,
      completedAt: at.add(const Duration(hours: 1)),
      exercises: [
        WorkoutExercise(
          exerciseId: 'press',
          slotId: 's.press',
          sets: [
            LoggedSet(
              type: SetType.working,
              index: 0,
              loggedAt: at,
              weight: 60,
              reps: 5,
            ),
          ],
        ),
      ],
    ),
  ]);
}

void main() {
  testWidgets('a set heavier than ever says so at once and keeps a medal', (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(
      prefs: {AppPrefs.keyTimerEnabled: false},
      seed: (_) => _seedBest(h),
    );

    await h.logSet('working-0', load: '60', count: '5');
    expect(find.byKey(const ValueKey('set_record_medal')), findsNothing);
    expect(find.textContaining('New record'), findsNothing);

    await h.logSet('working-1', load: '62.5', count: '5');
    expect(find.byKey(const ValueKey('set_record_medal')), findsOneWidget);
    expect(find.text('New record · Overhead Press · 62.5 kg'), findsOneWidget);
    // Not the yellow underline of text outside a Material.
    final banner = tester.widget<Text>(
      find.text('New record · Overhead Press · 62.5 kg'),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.byWidget(banner)))
          .style
          .decoration,
      isNot(TextDecoration.underline),
    );

    // Opened again to change it, the set keeps its medal.
    await tester.tap(find.textContaining('62.5 kg × 5'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(LoggedSetLine), findsOneWidget);
    expect(find.byKey(const ValueKey('set_record_medal')), findsOneWidget);
  });
}
