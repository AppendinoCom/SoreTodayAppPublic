import '../../domain/gym/equipment_catalogue.dart';
import '../../domain/gym/gym.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/gym/weight_series.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../common/unit_text.dart';

/// The weights a lifter picks from for [kind], in kilograms, in the unit
/// they see weights in.
List<double> weightChoices(WeightKind kind, WeightUnit unit) => switch (kind) {
  WeightKind.dumbbells =>
    unit == WeightUnit.kg
        ? GymWeights.dumbbellChoices
        : GymWeights.dumbbellChoicesLb,
  WeightKind.kettlebells => GymWeights.kettlebellChoices,
  WeightKind.plates =>
    unit == WeightUnit.kg
        ? _platesKg
        : [for (final lb in _platesLb) lb / 2.20462],
  WeightKind.stack || WeightKind.bands || WeightKind.none => const <double>[],
};

const List<double> _platesKg = [
  50.0,
  25,
  20,
  15,
  10,
  5,
  2.5,
  2,
  1.25,
  1,
  0.5,
  0.25,
];
const List<double> _platesLb = [100.0, 55, 45, 35, 25, 10, 5, 2.5, 1.25];

/// The weights of a list kind ticked in [weights]; the usual set when the
/// gym said nothing.
List<double> tickedWeights(GymWeights weights, WeightKind kind) =>
    switch (kind) {
      WeightKind.dumbbells => weights.dumbbellsOrUsual,
      WeightKind.kettlebells => weights.kettlebellsOrUsual,
      _ => const [],
    };

/// Whether [kilograms] is among [list], to the gram.
bool holdsWeight(List<double> list, num kilograms) =>
    list.any((w) => (w - kilograms).abs() < 0.001);

/// [weights] with [kilograms] of a list kind ticked or unticked. The first
/// change of a list that was unsaid starts from the usual set.
GymWeights toggledWeight(GymWeights weights, WeightKind kind, double kg) {
  final list = [...tickedWeights(weights, kind)];
  if (holdsWeight(list, kg)) {
    list.removeWhere((w) => (w - kg).abs() < 0.001);
  } else {
    list.add(kg);
  }
  return listWith(weights, kind, list);
}

/// [weights] with the list of [kind] back to the usual set.
GymWeights usualWeights(GymWeights weights, WeightKind kind) => switch (kind) {
  WeightKind.dumbbells => weights.copyWith(dumbbells: () => null),
  WeightKind.kettlebells => weights.copyWith(
    kettlebells: () => null,
    kettlebellCounts: () => null,
  ),
  WeightKind.plates => weights.copyWith(plates: () => null),
  WeightKind.stack => weights.copyWith(stack: () => null),
  WeightKind.bands => weights.copyWith(bands: () => null),
  WeightKind.none => weights,
};

/// [config] with the plate of [kilograms] ticked or unticked; the last
/// plate stays.
PlatesConfig toggledPlate(PlatesConfig config, double kilograms) =>
    config.hasPlate(kilograms)
    ? config.withoutPlate(kilograms)
    : config.withPlate(kilograms);

/// How the lifter says which dumbbells or kettlebells a gym has.
enum WeightListMode { range, pickEach }

/// A weight in the lifter's unit, with the unit: `12.5 kg`.
String gymWeight(AppLocalizations l10n, WeightUnit unit, num kilograms) =>
    '${formatNumber(unit.fromKg(kilograms), l10n.localeName)} ${unit.shownIn(l10n.localeName)}';

/// Range when the weights are mostly one even series, else Pick each.
WeightListMode defaultWeightListMode(List<double> ticked) {
  final series = WeightSeries.detect(ticked);
  return series != null && series.extras.length <= 6
      ? WeightListMode.range
      : WeightListMode.pickEach;
}

/// [ticked] as a series that writes the very same list back; with no
/// even series in it, the lightest alone is the range and the rest are
/// extras.
WeightSeries seriesOf(
  List<double> ticked,
  List<double> choices,
  WeightUnit unit,
) {
  final found = WeightSeries.detect(ticked, choices: choices);
  if (found != null) return found;
  final sorted = [...ticked]..sort();
  final first = sorted.isEmpty ? choices.first : sorted.first;
  return WeightSeries(
    lightest: first,
    heaviest: first,
    step: stepChoices(unit)[2],
    extras: sorted.skip(1).toList(),
    anchors: [...sorted, ...choices],
  );
}

/// The steps a range can go up in, in kilograms.
List<double> stepChoices(WeightUnit unit) => unit == WeightUnit.kg
    ? const [0.5, 1, 1.25, 2, 2.5, 4, 5]
    : [
        for (final lb in const [1.0, 2.5, 5, 10]) lb / 2.20462,
      ];

/// The weights to tick one by one: the usual choices and any odd one the
/// gym already has.
List<double> pickEachValues(List<double> choices, List<double> ticked) => [
  ...choices,
  for (final kg in ticked)
    if (!holdsWeight(choices, kg)) kg,
]..sort();

/// [weights] with the list of [kind] set to [list]. Kettlebells say how
/// many of each from then on: one of each unless set, and a weight taken
/// off the list takes its count along.
GymWeights listWith(GymWeights weights, WeightKind kind, List<double> list) =>
    switch (kind) {
      WeightKind.dumbbells => weights.copyWith(dumbbells: () => list),
      WeightKind.kettlebells => weights.copyWith(
        kettlebells: () => list,
        kettlebellCounts: () => {
          for (final MapEntry(:key, :value)
              in (weights.kettlebellCounts ?? const {}).entries)
            if (holdsWeight(list, key)) key: value,
        },
      ),
      _ => weights,
    };

/// The most kettlebells of one weight a lifter can say a gym has.
const int maxKettlebellCount = 10;

/// [weights] with [count] kettlebells of [kilograms]; the weight is on
/// the list from then on.
GymWeights withKettlebellCount(
  GymWeights weights,
  double kilograms,
  int count,
) {
  final list = [...tickedWeights(weights, WeightKind.kettlebells)];
  if (!holdsWeight(list, kilograms)) list.add(kilograms);
  final listed = listWith(weights, WeightKind.kettlebells, list);
  return listed.copyWith(
    kettlebellCounts: () => {
      ...?listed.kettlebellCounts,
      kilograms: count.clamp(1, maxKettlebellCount),
    },
  );
}

/// [weights] with [kilograms] on the list of [kind]: a weight typed in,
/// in kilograms. Nothing changes for a weight already there or one that
/// makes no sense.
GymWeights withTypedWeight(GymWeights weights, WeightKind kind, num? kg) {
  if (kg == null || !kg.isFinite || kg <= 0 || kg > 500) return weights;
  final list = tickedWeights(weights, kind);
  if (holdsWeight(list, kg)) return weights;
  return listWith(weights, kind, [...list, (kg * 1000).round() / 1000]);
}

/// How the lifter says which weights of [kind] a gym has when the sheet
/// opens. Kettlebells are counted one by one, so they open in Pick each.
WeightListMode openingWeightListMode(WeightKind kind, List<double> ticked) =>
    kind == WeightKind.kettlebells
    ? WeightListMode.pickEach
    : defaultWeightListMode(ticked);

/// Whether two lists hold the same weights, to the gram.
bool sameWeights(List<double> a, List<double> b) =>
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) (a[i] - b[i]).abs() < 0.0005]
        .every((same) => same);

/// How many kettlebells the gym has in all; `null` when it has not said
/// how many of each.
int? kettlebellTotal(GymWeights weights) {
  final list = weights.kettlebells;
  if (list == null || weights.kettlebellCounts == null) return null;
  return list.fold<int>(0, (sum, kg) => sum + weights.kettlebellCount(kg));
}
