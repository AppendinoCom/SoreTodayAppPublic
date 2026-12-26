import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/tips/tip_line.dart';

import '../workout_harness.dart';
import 'tips_support.dart';

const _noTimer = {AppPrefs.keyTimerEnabled: false};

/// The texts of the tip lines on the screen.
Finder _inTip(Finder matching) =>
    find.descendant(of: find.byType(SetTipLine), matching: matching);

String _fieldText(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

void main() {
  testWidgets('the set to do next shows what to load and why, the others '
      'nothing', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer, seed: (_) => seedEarlierWorkout(h));

    // One warm-up: 60 % of the 80 kg of last time, on the bar's plates.
    expect(find.text('47.5 kg × 6-10'), findsOneWidget);
    expect(find.text('60% of working weight'), findsOneWidget);
    expect(find.text('82.5 kg × 6-8'), findsNothing);

    await h.logSet('warmup-0', load: '47.5', count: '8');

    // The tip moves on to the first working set: the top of 6-8 was
    // reached last time, so one step up.
    expect(find.text('47.5 kg × 6-10'), findsNothing);
    expect(find.text('82.5 kg × 6-8'), findsOneWidget);
    expect(find.text('top reps last time'), findsOneWidget);
    expect(_inTip(find.byType(Text)), findsNWidgets(2));
  });

  testWidgets('a tap on the tip puts it into the fields of its row', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer, seed: (_) => seedEarlierWorkout(h));
    await h.logSet('warmup-0', load: '47.5', count: '8');

    await h.tap(find.text('82.5 kg × 6-8'));
    expect(_fieldText(tester, h.fieldOf('working-0', 0)), '82.5');
    // A range is something to reach: the reps stay the lifter's to type.
    expect(_fieldText(tester, h.fieldOf('working-0', 1)), '');

    await h.tap(h.tickOf('working-0'));
    final first = (await h.done('press')).sets.last;
    expect((first.weight, first.reps), (82.5, 8));

    // 75 kg × 9 was inside 8-10: same weight, and the top as the target.
    expect(find.text('75 kg × 10'), findsOneWidget);
    expect(find.text('more than 9 reps'), findsOneWidget);
    await h.tap(find.text('75 kg × 10'));
    expect(_fieldText(tester, h.fieldOf('working-1', 0)), '75');
    expect(_fieldText(tester, h.fieldOf('working-1', 1)), '10');
  });

  testWidgets('a tip names no RIR on a warm-up, nor on an exercise that '
      'does not track RIR', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer, seed: (_) => seedEarlierWorkout(h));

    // Bench press tracks RIR; its warm-up still gets none.
    expect(find.text('47.5 kg × 6-10'), findsOneWidget);
    expect(_inTip(find.textContaining('RIR')), findsNothing);

    // Cable fly has no RIR targets: neither its working set nor its drop
    // set (which the tips would take to RIR 0) names one.
    await h.tap(find.text('Cable fly'));
    expect(find.text('RIR'), findsNothing);
    expect(find.text('42.5 kg × 10-12'), findsOneWidget);
    await h.logSet('working-0', load: '40', count: '12');
    expect(find.text('30 kg'), findsOneWidget);
    expect(find.text('75% of working set'), findsOneWidget);
    expect(_inTip(find.textContaining('RIR')), findsNothing);
  });

  testWidgets('with the tips switched off no row has one', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {..._noTimer, AppPrefs.keyShowProgressTips: false},
      seed: (_) => seedEarlierWorkout(h, daysAgo: 14),
    );

    expect(_inTip(find.byType(Text)), findsNothing);
    expect(find.textContaining('since your last workout'), findsNothing);
    // The plates calculator has its own switch: it stays, for a weight
    // the lifter types.
    expect(find.byTooltip('Plates'), findsNothing);
    await tester.enterText(h.fieldOf('warmup-0', 0), '60');
    await tester.pump();
    expect(find.byTooltip('Plates'), findsOneWidget);
  });

  testWidgets('a finished workout shows no tips', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: _noTimer,
      seed: (workoutId) async {
        await seedEarlierWorkout(h);
        await h.workouts.setCompleted(workoutId, WorkoutHarness.start);
      },
    );
    await h.tap(find.text('Bench press'));

    expect(h.rowLabels, ['W1', '1', '2']);
    expect(find.byType(SetTipLine), findsNothing);
    expect(find.byTooltip('Plates'), findsNothing);
  });

  testWidgets('back after a break the exercise says so once', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: _noTimer,
      seed: (_) => seedEarlierWorkout(h, daysAgo: 14),
    );

    expect(
      find.text("14 days since your last workout. Don't add weight yet."),
      findsOneWidget,
    );
    await h.logSet('warmup-0', load: '47.5', count: '8');
    // The same weight as before the break, not a step up.
    expect(find.text('80 kg × 6-8'), findsOneWidget);
    expect(find.text('back from a break'), findsOneWidget);
  });

  testWidgets('a deload says so once and suggests a share of the usual', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: _noTimer,
      seed: (_) async {
        await seedEarlierWorkout(h);
        await makeBenchPressADeload(h);
      },
    );

    expect(
      find.text('Deload · RIR 3 or more. Go lighter today.'),
      findsOneWidget,
    );
    expect(find.text('37.5 kg × 6-10'), findsOneWidget);
    await h.logSet('warmup-0', load: '37.5', count: '8');
    expect(find.text('65 kg × 6-8'), findsOneWidget);
    expect(find.text('deload, 80% of usual'), findsOneWidget);

    // Once the exercise is done there is nothing left to say.
    await h.logSet('working-0', load: '65', count: '8');
    await h.logSet('working-1', load: '60', count: '10');
    await h.tap(find.text('Bench press'));
    expect(
      find.text('Deload · RIR 3 or more. Go lighter today.'),
      findsNothing,
    );
  });

  testWidgets('tips lay out in the dark theme', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {..._noTimer, AppPrefs.keyShowPlatesCalculator: false},
      brightness: Brightness.dark,
      seed: (_) => seedEarlierWorkout(h, daysAgo: 14),
    );

    expect(
      find.text("14 days since your last workout. Don't add weight yet."),
      findsOneWidget,
    );
    expect(find.text('47.5 kg × 6-10'), findsOneWidget);
    expect(find.text('60% of working weight'), findsOneWidget);
    await h.logSet('warmup-0', load: '47.5', count: '8');
    expect(find.text('back from a break'), findsOneWidget);
  });

  testWidgets('a lifter in pounds gets tips in 5 lb steps', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {
        ..._noTimer,
        AppPrefs.keyWeightUnit: 'lb',
        AppPrefs.keyShowPlatesCalculator: false,
      },
      seed: (_) => seedEarlierWorkout(h),
    );

    // 60 % of 80 kg is 105.8 lb: on the 5 lb grid, 105.
    expect(find.text('105 lb × 6-10'), findsOneWidget);
    await h.tap(find.text('105 lb × 6-10'));
    expect(_fieldText(tester, h.fieldOf('warmup-0', 0)), '105');
  });
}
