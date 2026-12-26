import '../model/slot.dart';
import 'progression_rule.dart';

/// The rules an exercise logged as [mode] can follow: the weight rules for
/// weight × reps, adding time for a timed exercise, nothing for text or
/// for time and distance.
List<ProgressionRule> rulesForMode(SetInputMode mode) => switch (mode) {
  SetInputMode.numeric => ProgressionRule.forRoutine,
  SetInputMode.time => const [ProgressionRule.none, ProgressionRule.time],
  SetInputMode.text ||
  SetInputMode.distance ||
  SetInputMode.choice => const [ProgressionRule.none],
};

/// The rule in force for [slot]: its own, else the [routine]'s, made to
/// fit how the slot is logged. Under a weight rule a timed exercise adds
/// time; a weight exercise never follows [ProgressionRule.time]; one
/// logged as text follows nothing.
ProgressionRule ruleOf(Slot slot, {ProgressionRule? routine}) =>
    _fitted(slot.progression ?? routine, slot.inputMode);

/// The rule [slot] follows when it has none of its own: the [routine]'s,
/// made to fit how the slot is logged.
ProgressionRule inheritedRuleOf(Slot slot, {ProgressionRule? routine}) =>
    _fitted(routine, slot.inputMode);

ProgressionRule _fitted(ProgressionRule? picked, SetInputMode mode) {
  if (picked == null || picked == ProgressionRule.none) {
    return ProgressionRule.none;
  }
  return switch (mode) {
    SetInputMode.numeric =>
      picked == ProgressionRule.time ? ProgressionRule.none : picked,
    SetInputMode.time => ProgressionRule.time,
    SetInputMode.text ||
    SetInputMode.distance ||
    SetInputMode.choice => ProgressionRule.none,
  };
}

/// [slot] with its own rule, or following its routine's (`null`).
Slot withRule(Slot slot, ProgressionRule? rule) => Slot.fromJson({
  ...slot.toJson()..remove('progression'),
  'progression': ?rule?.jsonName,
});
