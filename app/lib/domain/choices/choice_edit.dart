import '../model/slot.dart';
import '../program_resolver.dart';

/// The list with one more value at its end. A blank label adds nothing.
ChoiceScale addChoice(ChoiceScale scale, String label, {String? color}) {
  final trimmed = label.trim();
  if (trimmed.isEmpty) return scale;
  return scale.copyWith(
    values: [
      ...scale.values,
      ChoiceValue(trimmed, color: color),
    ],
  );
}

/// The value at [index] called [label]. Its old label is remembered, so
/// sets logged under it still find the value. A blank label changes
/// nothing.
ChoiceScale renameChoice(ChoiceScale scale, int index, String label) {
  final trimmed = label.trim();
  final value = scale.values[index];
  if (trimmed.isEmpty || trimmed == value.label) return scale;
  final former = {
    ...value.formerLabels,
    value.label,
  }.where((old) => old.toLowerCase() != trimmed.toLowerCase());
  return _withValue(
    scale,
    index,
    ChoiceValue(trimmed, color: value.color, formerLabels: former.toList()),
  );
}

/// The value at [index] in another colour; `null` takes the colour away.
ChoiceScale recolorChoice(ChoiceScale scale, int index, String? color) {
  final value = scale.values[index];
  return _withValue(
    scale,
    index,
    ChoiceValue(value.label, color: color, formerLabels: value.formerLabels),
  );
}

/// The value at [from] moved to [to], both places in the list before the
/// move.
ChoiceScale moveChoice(ChoiceScale scale, int from, int to) {
  if (from == to) return scale;
  final values = [...scale.values];
  final value = values.removeAt(from);
  values.insert(to.clamp(0, values.length), value);
  return scale.copyWith(values: values);
}

ChoiceScale removeChoice(ChoiceScale scale, int index) =>
    scale.copyWith(values: [...scale.values]..removeAt(index));

ChoiceScale withDirection(ChoiceScale scale, ScaleDirection direction) =>
    scale.copyWith(direction: direction);

/// The slot picking its load from [scale]. The list is the slot's own
/// copy; the name of a saved list it came from is not kept with it. A
/// list of the gym's bands keeps its role and target.
Slot withChoices(Slot slot, ChoiceScale scale) {
  return applySlotPatch(slot, {
    'input': SetInputMode.choice.name,
    'choices': ChoiceScale(
      values: scale.values,
      direction: scale.direction,
      source: scale.source,
      bandRole: scale.bandRole,
      target: scale.target,
    ).toJson(),
  });
}

ChoiceScale _withValue(ChoiceScale scale, int index, ChoiceValue value) =>
    scale.copyWith(values: [...scale.values]..[index] = value);
