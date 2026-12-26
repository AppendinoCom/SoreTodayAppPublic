import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workout_harness.dart';

Future<void> _back(WorkoutHarness h) => h.tap(find.byType(BackButton));

Finder get _sheet => find.byKey(const Key('leave_workout_sheet'));

void main() {
  testWidgets('a workout only opened is thrown away quietly on leaving', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await _back(h);
    expect(_sheet, findsNothing);
    expect(find.text('open'), findsOneWidget);
    // Nothing is left running for the watch or the lock screen.
    expect(await h.workouts.find(h.workoutId), isNull);
    expect(
      await h.workouts.latestOpenWorkoutId(since: WorkoutHarness.start),
      isNull,
    );
  });

  testWidgets('leaving with a set logged asks; a tap outside keeps it', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    await _back(h);
    expect(_sheet, findsOneWidget);
    expect(find.text('Keep workout running'), findsOneWidget);
    expect(find.text('Finish workout'), findsWidgets);
    expect(find.text('Discard workout'), findsOneWidget);
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    final workout = await h.workout();
    expect(workout.completedAt, isNull);
    expect(workout.exercises, isNotEmpty);
  });

  testWidgets('Keep workout running leaves the workout open', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    await _back(h);
    await h.tap(find.text('Keep workout running'));
    expect(find.text('open'), findsOneWidget);
    expect(
      await h.workouts.latestOpenWorkoutId(since: WorkoutHarness.start),
      h.workoutId,
    );
  });

  testWidgets('Cancel stays on the workout', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    await _back(h);
    await h.tap(find.text('Cancel'));
    expect(find.text('open'), findsNothing);
    expect(find.text('Bench press'), findsWidgets);
  });

  testWidgets('Finish workout saves what was done', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    await _back(h);
    await h.tap(
      find.descendant(of: _sheet, matching: find.text('Finish workout')),
    );
    final workout = await h.workout();
    expect(workout.completedAt, isNotNull);
    expect(workout.exercises.single.sets, hasLength(1));
  });

  testWidgets('Discard workout asks first, then throws it away', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    await _back(h);
    await h.tap(find.text('Discard workout'));
    expect(find.text('Discard this workout?'), findsOneWidget);
    await h.tap(find.text('Discard workout').last);
    expect(find.text('open'), findsOneWidget);
    expect(await h.workouts.find(h.workoutId), isNull);
  });

  testWidgets('a value typed but not ticked counts as work', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await tester.enterText(h.fieldOf('working-0', 0), '80');
    await tester.pump();
    await _back(h);
    expect(_sheet, findsOneWidget);
    expect(await h.workouts.find(h.workoutId), isNotNull);
  });

  testWidgets("Android's back takes the same way", (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_sheet, findsOneWidget);
  });

  testWidgets('a swipe from the left edge takes the same way', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open();
    await h.logSet('working-0', load: '80', count: '8');
    await tester.flingFrom(const Offset(5, 400), const Offset(250, 0), 1500);
    await tester.pumpAndSettle();
    expect(_sheet, findsOneWidget);
  });

  testWidgets('a finished workout is left without a question', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      seed: (id) => h.workouts.setCompleted(id, WorkoutHarness.start),
    );
    await _back(h);
    expect(_sheet, findsNothing);
    expect(find.text('open'), findsOneWidget);
    expect(await h.workouts.find(h.workoutId), isNotNull);
  });
}
