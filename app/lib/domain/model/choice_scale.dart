import 'band_role.dart';

export 'band_role.dart';

/// Which way a [ChoiceScale] runs: whether a value later in the list is
/// harder or easier than the one before it. A thicker resistance band is
/// harder; a thicker assistance band (pull-ups, dips) is easier.
enum ScaleDirection {
  /// Later values are harder.
  harder,

  /// Later values are easier.
  easier;

  static ScaleDirection fromJson(Object? name) =>
      name == ScaleDirection.easier.name
      ? ScaleDirection.easier
      : ScaleDirection.harder;
}

/// One value a set's load can be picked from: a label the lifter chose,
/// e.g. `Green`, `Level 3` or `Pin 5`, and the colour it is shown in.
class ChoiceValue {
  const ChoiceValue(this.label, {this.color, this.formerLabels = const []});

  factory ChoiceValue.fromJson(Map<String, Object?> json) => ChoiceValue(
    json['label']! as String,
    color: json['color'] as String?,
    formerLabels: (json['aka'] as List<Object?>?)?.cast<String>() ?? const [],
  );

  final String label;

  /// `#RRGGBB`, or `null` for a value without a colour.
  final String? color;

  /// What the value was called before it was renamed. Logged sets keep the
  /// label they were logged with, so these still find their value.
  final List<String> formerLabels;

  /// Whether [text] names this value, now or before a rename.
  bool isNamed(String text) {
    final wanted = _key(text);
    return _key(label) == wanted || formerLabels.any((l) => _key(l) == wanted);
  }

  Map<String, Object?> toJson() => {
    'label': label,
    'color': ?color,
    if (formerLabels.isNotEmpty) 'aka': formerLabels,
  };
}

String _key(String text) => text.trim().toLowerCase();

/// Where the values of a [ChoiceScale] come from.
enum ChoiceSource {
  /// The list's own values.
  own,

  /// The bands of the gym the workout is in, lightest first; a band
  /// role ([ChoiceScale.bandRole]) says which way they run.
  gymBands;

  static ChoiceSource fromJson(Object? name) =>
      name == gymBands.name ? gymBands : own;
}

/// An ordered list of labelled values a set's load is picked from instead
/// of typing a weight: band colours, machine levels, pin positions. Reps
/// stay numbers. The order says which value is harder ([direction]).
///
/// A list can also stand for the bands of the gym the workout is in
/// ([ChoiceSource.gymBands]): then the values are filled in from that gym
/// where the workout is laid out (`domain/bands/band_scale.dart`), and the
/// values stored with it are only a plain colour ladder for a reader that
/// does not know gyms.
///
/// A logged set stores the label it was logged with (`weightText`), so its
/// history reads the same however the list changes later.
class ChoiceScale {
  const ChoiceScale({
    this.values = const [],
    this.direction = ScaleDirection.harder,
    this.name,
    this.source = ChoiceSource.own,
    this.bandRole,
    this.target,
  });

  factory ChoiceScale.fromJson(Map<String, Object?> json) => ChoiceScale(
    name: json['name'] as String?,
    direction: ScaleDirection.fromJson(json['laterIs']),
    values: [
      for (final value in (json['values'] as List<Object?>? ?? const []))
        ChoiceValue.fromJson(value! as Map<String, Object?>),
    ],
    source: ChoiceSource.fromJson(json['source']),
    bandRole: BandRole.fromJson(json['band']),
    target: json['target'] as String?,
  );

  final List<ChoiceValue> values;
  final ScaleDirection direction;

  /// What the list is called, for a saved list the lifter picks from.
  final String? name;

  final ChoiceSource source;

  /// What a band does in the exercise, for a list of bands.
  final BandRole? bandRole;

  /// The value the plan aims at, e.g. the band to use: a label of the list.
  final String? target;

  /// The list stands for the bands of the workout's gym.
  bool get isGymBands => source == ChoiceSource.gymBands;

  bool get isEmpty => values.isEmpty;

  /// The place of the value [label] names in the list, or `null` when it
  /// is not on the list (typed before the list existed, or since removed).
  int? indexOf(String? label) {
    if (label == null) return null;
    final index = values.indexWhere((value) => value.isNamed(label));
    return index < 0 ? null : index;
  }

  ChoiceValue? valueOf(String? label) {
    final index = indexOf(label);
    return index == null ? null : values[index];
  }

  /// How hard the value [label] names is: 0 for the easiest value, one
  /// more for each harder one. `null` for a label not on the list.
  int? difficultyOf(String? label) {
    final index = indexOf(label);
    if (index == null) return null;
    return direction == ScaleDirection.harder
        ? index
        : values.length - 1 - index;
  }

  /// The value one step harder than [label]; `null` when it is the hardest
  /// or not on the list.
  ChoiceValue? harderThan(String? label) => _step(label, 1);

  /// The value one step easier than [label].
  ChoiceValue? easierThan(String? label) => _step(label, -1);

  ChoiceValue? _step(String? label, int harder) {
    final index = indexOf(label);
    if (index == null) return null;
    final next = direction == ScaleDirection.harder
        ? index + harder
        : index - harder;
    return next < 0 || next >= values.length ? null : values[next];
  }

  /// The values from the easiest to the hardest.
  List<ChoiceValue> get easiestFirst =>
      direction == ScaleDirection.harder ? values : values.reversed.toList();

  ChoiceScale copyWith({
    List<ChoiceValue>? values,
    ScaleDirection? direction,
    String? name,
    ChoiceSource? source,
    BandRole? Function()? bandRole,
    String? Function()? target,
  }) => ChoiceScale(
    values: values ?? this.values,
    direction: direction ?? this.direction,
    name: name ?? this.name,
    source: source ?? this.source,
    bandRole: bandRole == null ? this.bandRole : bandRole(),
    target: target == null ? this.target : target(),
  );

  Map<String, Object?> toJson() => {
    'name': ?name,
    if (isGymBands) 'source': source.name,
    'band': ?bandRole?.name,
    'target': ?target,
    'laterIs': direction.name,
    'values': [for (final value in values) value.toJson()],
  };
}
