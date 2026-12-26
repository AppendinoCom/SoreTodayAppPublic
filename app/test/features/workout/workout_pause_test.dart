import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/workout/rest/rest_timer_controller.dart';

import 'workout_harness.dart';

void main() {
  testWidgets('a paused workout holds its clock and rest, and goes on where it '
      'stopped', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    ProviderContainer container() =>
        ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

    await h.logSet('working-0', load: '100', count: '5');
    await h.wait(10);
    final left = container().read(restTimerProvider)!.timer.secondsLeft(h.now);

    await h.tap(find.byKey(const ValueKey('workout_menu')));
    await h.tap(find.text('Pause workout'));
    expect(find.byKey(const Key('workout_paused_card')), findsOneWidget);
    expect(container().read(restTimerProvider), isNull);
    expect((await h.workouts.find(h.workoutId))?.pausedAt, isNotNull);

    await h.wait(600);
    await h.tap(find.byKey(const Key('workout_resume')));
    expect(find.byKey(const Key('workout_paused_card')), findsNothing);
    final rest = container().read(restTimerProvider)?.timer;
    expect(rest?.secondsLeft(h.now), left);
    final workout = await h.workouts.find(h.workoutId);
    expect((workout?.pausedSeconds, workout?.pausedAt), (600, null));
  });

  testWidgets('logging a set goes on with a paused workout', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.tap(find.byKey(const ValueKey('workout_menu')));
    await h.tap(find.text('Pause workout'));
    await h.wait(120);
    await h.logSet('working-0', load: '100', count: '5');
    final workout = await h.workouts.find(h.workoutId);
    expect((workout?.pausedSeconds, workout?.pausedAt), (120, null));
    expect(find.byKey(const Key('workout_paused_card')), findsNothing);
  });
}
