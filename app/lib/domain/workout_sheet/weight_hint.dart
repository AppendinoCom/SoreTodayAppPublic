import '../settings/weight_step.dart';
import '../settings/weight_unit.dart';
import '../workout_sheet.dart';

final _change = RegExp(r'^([+-]?)\s*(\d+(?:[.,]\d+)?)\s*(%|kg|lbs?)?$');

/// [base] (kilograms) after a planned change of load such as `-25%`, `+10%`,
/// `-5 lbs` or `-5` (kilograms). An unreadable change leaves the weight as
/// it is.
num applyWeightChange(num base, String? change) {
  final match = change == null ? null : _change.firstMatch(change.trim());
  if (match == null) return base;
  final amount = double.parse(match.group(2)!.replaceAll(',', '.'));
  final signed = match.group(1) == '-' ? -amount : amount;
  final changed = switch (match.group(3)) {
    '%' => base * (1 + signed / 100),
    'lb' || 'lbs' => base + WeightUnit.lb.toKg(signed),
    _ => base + signed,
  };
  return changed < 0 ? 0 : changed;
}

/// The load a set extension starts from: the weight of the set before it
/// in this workout with every planned change since applied (`-25%` once
/// for the first drop set, twice for the second while the first is not
/// logged). `null` for other sets, for one whose load the plan gives, and
/// while no set before it has a weight.
num? carriedWeight(ExerciseSheet sheet, SetLine line) {
  if (!line.isExtension || line.hasPlannedLoad) return null;
  num? weight;
  for (final other in sheet.lines) {
    if (other.isWarmup) continue;
    final isTarget = other.type == line.type && other.index == line.index;
    final logged = other.logged?.weight;
    if (!isTarget && logged != null) {
      weight = logged;
    } else if (other.isExtension && weight != null) {
      weight = applyWeightChange(weight, other.planned?.weightChange);
    }
    if (isTarget) return weight;
  }
  return null;
}

/// [value] on the nearest multiple of [step].
double roundToStep(num value, double step) =>
    step <= 0 ? value.toDouble() : (value / step).round() * step;

/// [carried] (see [carriedWeight]) in the lifter's [unit], on a weight they
/// can load: the step of suggestions they picked, else half the unit's
/// usual step.
double carriedShown(num carried, WeightUnit unit, SuggestedWeightStep step) =>
    roundToStep(unit.fromKg(carried), step.stepIn(unit) ?? unit.step / 2);
