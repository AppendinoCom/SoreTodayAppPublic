import '../settings/app_prefs.dart';
import 'gym_bands.dart';

export 'gym_bands.dart';

/// The weights of a pin-loaded machine stack, in kilograms: from [min] to
/// [max] in steps of [step].
class WeightStack {
  const WeightStack({this.min = 5, this.max = 100, this.step = 5})
    : assert(step > 0, 'a stack goes up in steps');

  /// Reads a stored stack; `null` when it makes no sense.
  static WeightStack? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final min = _weight(json['min']);
    final max = _weight(json['max']);
    final step = _weight(json['step']);
    if (min == null || max == null || step == null) return null;
    if (step <= 0 || max <= min) return null;
    return WeightStack(min: min, max: max, step: step);
  }

  final num min;
  final num max;
  final num step;

  /// Every weight of the stack, lightest first.
  List<double> get weights {
    final count = ((max - min) / step + 1e-6).floor();
    return [for (var i = 0; i <= count; i++) _round(min + i * step)];
  }

  Map<String, Object?> toJson() => {'min': min, 'max': max, 'step': step};

  @override
  bool operator ==(Object other) =>
      other is WeightStack &&
      other.min == min &&
      other.max == max &&
      other.step == step;

  @override
  int get hashCode => Object.hash(min, max, step);
}

/// The weights a gym has where it matters: which dumbbells and
/// kettlebells, the bar and plates, the machine stacks. All kilograms.
///
/// A `null` field means the gym has not said; then the usual weights are
/// assumed (and for bar and plates, the lifter's own settings).
class GymWeights {
  const GymWeights({
    this.dumbbells,
    this.kettlebells,
    this.kettlebellCounts,
    this.plates,
    this.stack,
    this.bands,
  });

  /// Reads stored weights; anything that makes no sense is left unsaid.
  factory GymWeights.fromJson(Map<String, Object?> json) {
    final plates = json['plates'];
    return GymWeights(
      dumbbells: _list(json['dumbbells']),
      kettlebells: _list(json['kettlebells']),
      kettlebellCounts: _counts(json['kettlebellCounts']),
      plates: plates is Map<String, Object?>
          ? PlatesConfig.fromJson(plates)
          : null,
      stack: WeightStack.fromJson(json['stack']),
      bands: _bands(bandsFromJson(json['bands'])),
    );
  }

  /// Nothing said: the usual weights everywhere.
  static const unsaid = GymWeights();

  /// The fixed dumbbells a gym usually has: 1 to 10 kg in ones, then in
  /// 2.5 kg steps to 50.
  static final List<double> usualDumbbells = [
    for (var kg = 1; kg <= 10; kg++) kg.toDouble(),
    for (var kg = 12.5; kg <= 50; kg += 2.5) kg,
  ];

  static const List<double> usualKettlebells = [
    4, 6, 8, 10, 12, 14, 16, 20, 24, 28, 32, 36, 40, 48, //
  ];

  /// The dumbbells a lifter picks from in the editor, in kilograms.
  static final List<double> dumbbellChoices = [
    for (var kg = 1; kg <= 10; kg++) kg.toDouble(),
    for (var kg = 12.5; kg <= 80; kg += 2.5) kg,
  ];

  /// The dumbbells in pounds a lifter picks from, stored in kilograms.
  static final List<double> dumbbellChoicesLb = [
    for (var lb = 2.5; lb <= 10; lb += 2.5) _fromLb(lb),
    for (var lb = 15; lb <= 150; lb += 5) _fromLb(lb.toDouble()),
  ];

  static const List<double> kettlebellChoices = [
    2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 32, 36, 40, 44, //
    48,
  ];

  final List<double>? dumbbells;
  final List<double>? kettlebells;

  /// How many kettlebells of a weight the gym has, for the weights it has
  /// more than one of (kilograms to a count; a weight not in it counts
  /// one). `null` when the gym has not said: then nothing is limited by
  /// how many there are, as for a gym stored before counts existed.
  final Map<double, int>? kettlebellCounts;
  final PlatesConfig? plates;
  final WeightStack? stack;

  /// The bands the gym has, lightest first: the order is the band ladder.
  /// `null` (or nothing listed) when the gym has not said: a gym with bands
  /// ticked then has bands of unknown colours and strengths.
  final List<GymBand>? bands;

  /// The listed bands, none when the gym has not said.
  List<GymBand> get bandList => bands ?? const [];

  bool get isUnsaid =>
      dumbbells == null &&
      kettlebells == null &&
      kettlebellCounts == null &&
      plates == null &&
      stack == null &&
      bands == null;

  List<double> get dumbbellsOrUsual => dumbbells ?? usualDumbbells;
  List<double> get kettlebellsOrUsual => kettlebells ?? usualKettlebells;
  WeightStack get stackOrUsual => stack ?? const WeightStack();

  /// How many kettlebells of [kilograms] the gym has: one unless it said
  /// more.
  int kettlebellCount(num kilograms) =>
      kettlebellCounts?[_round(kilograms)] ?? 1;

  /// The kettlebells to load an exercise that holds [atLeast] at once:
  /// the weights the gym has that many of. `null` when it cannot say
  /// (no list, or no counts), and nothing is then left out.
  List<double>? kettlebellsWith(int atLeast) {
    final list = kettlebells;
    if (list == null || kettlebellCounts == null) return null;
    return [
      for (final kg in list)
        if (kettlebellCount(kg) >= atLeast) kg,
    ];
  }

  /// The bar and plates: the gym's own, else the lifter's settings.
  PlatesConfig platesOr(PlatesConfig settings) => plates ?? settings;

  GymWeights copyWith({
    List<double>? Function()? dumbbells,
    List<double>? Function()? kettlebells,
    Map<double, int>? Function()? kettlebellCounts,
    PlatesConfig? Function()? plates,
    WeightStack? Function()? stack,
    List<GymBand>? Function()? bands,
  }) => GymWeights(
    dumbbells: dumbbells == null ? this.dumbbells : _tidy(dumbbells()),
    kettlebells: kettlebells == null ? this.kettlebells : _tidy(kettlebells()),
    kettlebellCounts: kettlebellCounts == null
        ? this.kettlebellCounts
        : _tidyCounts(kettlebellCounts()),
    plates: plates == null ? this.plates : plates(),
    stack: stack == null ? this.stack : stack(),
    bands: bands == null ? this.bands : _bands(bands()),
  );

  Map<String, Object?> toJson() => {
    'dumbbells': ?dumbbells,
    'kettlebells': ?kettlebells,
    'kettlebellCounts': ?_countsJson(kettlebellCounts),
    'plates': ?plates?.toJson(),
    'stack': ?stack?.toJson(),
    'bands': ?bands?.map((band) => band.toJson()).toList(),
  };

  @override
  bool operator ==(Object other) =>
      other is GymWeights &&
      _sameList(other.dumbbells, dumbbells) &&
      _sameList(other.kettlebells, kettlebells) &&
      _sameCounts(other.kettlebellCounts, kettlebellCounts) &&
      _samePlates(other.plates, plates) &&
      other.stack == stack &&
      _sameBands(other.bands, bands);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(dumbbells ?? const []),
    Object.hashAll(kettlebells ?? const []),
    Object.hashAllUnordered(
      kettlebellCounts?.entries.map((e) => Object.hash(e.key, e.value)) ??
          const [],
    ),
    Object.hashAll(plates?.plates ?? const []),
    stack,
    Object.hashAll(bands ?? const []),
  );

  /// An empty list is as good as none: the gym has not said.
  static List<GymBand>? _bands(List<GymBand>? bands) =>
      bands == null || bands.isEmpty ? null : List.unmodifiable(bands);

  static List<double>? _list(Object? json) {
    if (json is! List<Object?>) return null;
    return _tidy([
      for (final value in json)
        if (_weight(value) case final num kg when kg > 0) kg.toDouble(),
    ]);
  }

  /// Stored counts: `[{"kg": 16, "count": 2}]`.
  static Map<double, int>? _counts(Object? json) {
    if (json is! List<Object?>) return null;
    return _tidyCounts({
      for (final entry in json.whereType<Map<String, Object?>>())
        if ((_weight(entry['kg']), entry['count']) case (
          final num kg,
          final int count,
        ))
          kg.toDouble(): count,
    });
  }

  static List<Map<String, Object?>>? _countsJson(Map<double, int>? counts) {
    if (counts == null) return null;
    return [
      for (final kg in counts.keys.toList()..sort())
        {'kg': kg, 'count': counts[kg]},
    ];
  }

  /// Counts to the gram, only those above one (one is what a weight in
  /// the list means anyway).
  static Map<double, int>? _tidyCounts(Map<double, int>? counts) {
    if (counts == null) return null;
    return {
      for (final MapEntry(:key, :value) in counts.entries)
        if (key > 0 && value > 1) _round(key): value,
    };
  }

  /// Each weight once, to the gram, lightest first.
  static List<double>? _tidy(List<double>? weights) {
    if (weights == null) return null;
    final grams = {for (final kg in weights) (kg * 1000).round()};
    return [for (final g in grams.toList()..sort()) g / 1000];
  }
}

num? _weight(Object? value) =>
    value is num && value.isFinite && value >= 0 ? value : null;

double _round(num kilograms) => (kilograms * 1000).round() / 1000;

double _fromLb(double pounds) => _round(pounds / 2.20462);

bool _sameList(List<double>? a, List<double>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _sameCounts(Map<double, int>? a, Map<double, int>? b) {
  if (a == null || b == null) return a == b;
  return a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
}

bool _sameBands(List<GymBand>? a, List<GymBand>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _samePlates(PlatesConfig? a, PlatesConfig? b) {
  if (a == null || b == null) return a == b;
  return a.barWeight == b.barWeight &&
      a.dumbbellHandleWeight == b.dumbbellHandleWeight &&
      a.otherBarWeight == b.otherBarWeight &&
      _sameList(
        [for (final p in a.plates) p.toDouble()],
        [for (final p in b.plates) p.toDouble()],
      );
}
