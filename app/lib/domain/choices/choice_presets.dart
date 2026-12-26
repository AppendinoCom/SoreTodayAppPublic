import '../model/choice_scale.dart';

/// The setting the lifter's saved lists are stored under, as a JSON list
/// of [ChoiceScale]s with their names.
const savedScalesKey = 'choiceScales';

/// The colours of the built-in band lists, from the lightest band to the
/// strongest, as most band sets run.
const _bandColours = [
  ChoiceValue('Yellow', color: '#F9D648'),
  ChoiceValue('Red', color: '#D94141'),
  ChoiceValue('Green', color: '#3E9B4F'),
  ChoiceValue('Blue', color: '#3C6FD1'),
  ChoiceValue('Black', color: '#2B2B2B'),
  ChoiceValue('Purple', color: '#7B4FC4'),
];

/// Which built-in list a preset is; the UI names it.
enum BuiltInScale {
  /// Bands that make the exercise harder: a stronger band is harder.
  resistanceBands,

  /// Bands that help (pull-ups, dips): a stronger band is easier.
  assistanceBands,
}

/// The values of a built-in list, from the lightest band to the strongest.
ChoiceScale builtInScale(BuiltInScale kind) => ChoiceScale(
  values: _bandColours,
  direction: kind == BuiltInScale.resistanceBands
      ? ScaleDirection.harder
      : ScaleDirection.easier,
);

/// The lifter's saved lists as stored under [savedScalesKey]. Anything
/// that is not a named list is left out.
List<ChoiceScale> savedScalesOf(Object? stored) => [
  if (stored is List<Object?>)
    for (final entry in stored)
      if (entry is Map<String, Object?>) ChoiceScale.fromJson(entry),
].where((scale) => (scale.name ?? '').trim().isNotEmpty).toList();

/// [saved] with [scale] kept under [name]; a list of the same name (case
/// aside) is replaced, so saving again updates it.
List<ChoiceScale> withSavedScale(
  List<ChoiceScale> saved,
  ChoiceScale scale,
  String name,
) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return saved;
  final named = ChoiceScale(
    values: [
      for (final value in scale.values)
        ChoiceValue(value.label, color: value.color),
    ],
    direction: scale.direction,
    name: trimmed,
  );
  final at = saved.indexWhere(
    (s) => s.name!.toLowerCase() == trimmed.toLowerCase(),
  );
  return at < 0 ? [...saved, named] : ([...saved]..[at] = named);
}

/// [saved] without the list called [name].
List<ChoiceScale> withoutSavedScale(List<ChoiceScale> saved, String name) =>
    saved.where((s) => s.name != name).toList();

/// The stored form of [saved].
List<Map<String, Object?>> savedScalesJson(List<ChoiceScale> saved) => [
  for (final scale in saved) scale.toJson(),
];
