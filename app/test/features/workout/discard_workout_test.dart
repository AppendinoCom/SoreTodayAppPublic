import 'package:flutter_test/flutter_test.dart';

import 'workout_harness.dart';

Future<void> _openWorkoutMenu(WorkoutHarness h) =>
    h.tap(find.byTooltip('Workout actions'));

void main() {
  testWidgets('a program workout is thrown away whole and its day stays', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    expect(h.signals.doneAt, isNotNull, reason: 'a rest is running');

    // Asked first; Cancel keeps everything.
    await _openWorkoutMenu(h);
    await h.tap(find.text('Discard workout'));
    expect(find.text('Discard this workout?'), findsOneWidget);
    await h.tap(find.text('Cancel'));
    expect((await h.workout()).exercises, isNotEmpty);

    await _openWorkoutMenu(h);
    await h.tap(find.text('Discard workout'));
    await h.tap(find.text('Discard workout').last);

    // Back behind the workout, with nothing of it kept.
    expect(find.text('open'), findsOneWidget);
    expect(await h.workouts.find(h.workoutId), isNull);
    expect(await h.db.select(h.db.workouts).get(), isEmpty);
    expect(await h.db.select(h.db.loggedSets).get(), isEmpty);
    // The rest of the thrown-away workout no longer runs.
    expect(h.signals.doneAt, isNull);
    // Nothing is open, so the day can be started again.
    expect(
      await h.workouts.latestOpenWorkoutId(since: WorkoutHarness.start),
      isNull,
    );
  });

  testWidgets('starting over stays a separate action that keeps the workout', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await _openWorkoutMenu(h);
    expect(find.text('Reset workout'), findsOneWidget);
    expect(find.text('Discard workout'), findsOneWidget);
  });

  testWidgets('a finished workout is not offered to discard', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      seed: (id) => h.workouts.setCompleted(id, WorkoutHarness.start),
    );
    expect(find.byTooltip('Workout actions'), findsNothing);
    expect(find.text('Discard workout'), findsNothing);
  });

  testWidgets('a free workout is discarded the same way', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(free: ['press']);
    await _openWorkoutMenu(h);
    await h.tap(find.text('Discard workout'));
    await h.tap(find.text('Discard workout').last);
    expect(find.text('open'), findsOneWidget);
    expect(await h.workouts.find(h.workoutId), isNull);
  });
}
