import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/progression/progression_rule.dart';
import 'package:soretoday/domain/progression/rule_step.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';

import 'tips_support.dart';

SlotTips _tips(
  List<PlannedSet> sets, {
  ProgressionRule? own,
  ProgressionRule? routine,
  ExerciseHistory history = const ExerciseHistory(),
  SetInputMode mode = SetInputMode.numeric,
  DateTime? lastTrainedAt,
  AppPrefs prefs = const AppPrefs(),
  WeekEffort week = WeekEffort.none,
}) => suggestSlot(
  slot: Slot(
    id: 's1',
    exerciseId: 'squat',
    sets: sets,
    inputMode: mode,
    progression: own,
  ),
  prefs: prefs,
  now: now,
  history: history,
  lastTrainedAt: lastTrainedAt,
  routineRule: routine,
  week: week,
);

void main() {
  final hit = lastTime([(100, 5), (100, 5), (100, 5)]);

  test('without a rule the tips are as they were', () {
    final tips = _tips(plan(['5', '5', '5']), history: hit);

    expect(tips.of(SetType.working, 0)!.reason, TipReason.historyIncrease);
    expect(tips.of(SetType.working, 0)!.rule, isNull);
  });

  test('the routine\'s rule gives every working set its step', () {
    final tips = _tips(
      plan(['5', '5', '5'], warmups: 2),
      history: hit,
      routine: ProgressionRule.linear,
    );

    for (var index = 0; index < 3; index++) {
      final tip = tips.of(SetType.working, index)!;
      expect(tip.reason, TipReason.rule);
      expect(tip.weight, 102.5);
      expect(tip.change, 2.5);
      expect(tip.rule!.outcome, RuleOutcome.up);
    }
    // The warm-ups count from the rule's weight: 50 and 70 % of 102.5.
    expect(tips.of(SetType.warmup, 0)!.weight, 52.5);
    expect(tips.of(SetType.warmup, 1)!.weight, 72.5);
  });

  test('a slot that says "no rule" keeps the usual tips', () {
    final tips = _tips(
      plan(['5', '5', '5']),
      history: hit,
      own: ProgressionRule.none,
      routine: ProgressionRule.linear,
    );

    expect(tips.of(SetType.working, 0)!.reason, isNot(TipReason.rule));
  });

  test('Greyskull: the last working set is as many reps as possible', () {
    final tips = _tips(
      plan(['5', '5', '5']),
      history: hit,
      own: ProgressionRule.greyskull,
    );

    expect(tips.of(SetType.working, 1)!.orMore, isFalse);
    expect(tips.of(SetType.working, 2)!.orMore, isTrue);
  });

  test('what is done today does not move the rule\'s weight', () {
    final tips = suggestSets(
      plan: plan(['5', '5']),
      grid: kgGrid,
      now: now,
      history: hit,
      logged: [logged(0, 102.5, 3)],
      rule: ProgressionRule.linear,
    );

    expect(tips.of(SetType.working, 1)!.weight, 102.5);
  });

  test('a deload week keeps its deload tips', () {
    final tips = _tips(
      plan(['5', '5'], rir: 4),
      history: hit,
      routine: ProgressionRule.linear,
      week: const WeekEffort(previousRir: 1),
    );

    expect(tips.of(SetType.working, 0)!.reason, TipReason.deload);
  });

  test('a light week that is no deload still follows the rule', () {
    final tips = _tips(
      plan(['5', '5'], rir: 4),
      history: hit,
      routine: ProgressionRule.linear,
    );

    final tip = tips.of(SetType.working, 0)!;
    expect(tip.reason, TipReason.rule);
    expect(tip.rule, isNotNull);
  });

  test('after a break the increase waits', () {
    final tips = _tips(
      plan(['5', '5'], warmups: 1),
      history: lastTime([(100, 5), (100, 5)], daysAgo: 20),
      routine: ProgressionRule.linear,
    );

    final tip = tips.of(SetType.working, 0)!;
    expect(tip.reason, TipReason.afterBreak);
    expect(tip.weight, 100);
    expect(tip.rule, isNotNull);
    expect(tips.breakDays, 20);
    expect(tips.of(SetType.warmup, 0)!.weight, 60);
  });

  test('no history: the rule is quiet and the usual tips stay', () {
    final tips = _tips(plan(['5']), routine: ProgressionRule.linear);

    expect(tips.sets.single, isNull);
  });

  test('a timed exercise gets the time the rule asks for', () {
    final history = ExerciseHistory(
      sessions: [
        session(3, [logged(0, 30, null), logged(1, 30, null)]),
      ],
    );
    final tips = _tips(
      [
        warm(),
        ...plan(['30', '30']),
      ],
      history: history,
      mode: SetInputMode.time,
      routine: ProgressionRule.linear,
    );

    expect(tips.sets.first, isNull, reason: 'no warm-up tip by time');
    final tip = tips.of(SetType.working, 0)!;
    expect(tip.seconds, 35);
    expect(tip.weight, isNull);
    expect(tip.rule!.outcome, RuleOutcome.timeUp);
    expect(
      _tips(plan(['30']), history: history, mode: SetInputMode.time).sets,
      isEmpty,
    );
  });

  test('tips switched off: nothing, rule or not', () {
    final tips = _tips(
      plan(['5']),
      history: hit,
      routine: ProgressionRule.linear,
      prefs: const AppPrefs(showProgressTips: false),
    );

    expect(tips.sets, isEmpty);
  });
}
