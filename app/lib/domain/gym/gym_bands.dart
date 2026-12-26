/// One colour of the fixed palette bands are given: a plain colour with an
/// English name. Bands are told apart by colour, so the palette is small
/// and the names are the words people use.
class BandColour {
  const BandColour(this.name, this.hex);

  final String name;

  /// `#RRGGBB`.
  final String hex;
}

/// The colours a band can be: the swatches of the app's lists, named.
const bandPalette = [
  BandColour('Yellow', '#F9D648'),
  BandColour('Orange', '#F08A2C'),
  BandColour('Red', '#D94141'),
  BandColour('Pink', '#E06AA6'),
  BandColour('Purple', '#7B4FC4'),
  BandColour('Blue', '#3C6FD1'),
  BandColour('Green', '#3E9B4F'),
  BandColour('Brown', '#8B5A2B'),
  BandColour('Black', '#2B2B2B'),
  BandColour('Grey', '#9E9E9E'),
];

/// The palette colour of [hex], or `null` for a colour not on it.
BandColour? bandColourOf(String? hex) {
  if (hex == null) return null;
  final wanted = hex.toUpperCase();
  for (final colour in bandPalette) {
    if (colour.hex == wanted) return colour;
  }
  return null;
}

/// Most bands of one kind a gym can say it has.
const maxBandCount = 20;

/// One band a gym has: its colour, a name if the lifter gave it one, how
/// strong it is if known, and how many there are.
///
/// Bands are sold by a range of pull (`11–16 kg` across its stretch), so
/// the strength is a range; one value is a range from it to itself. Many
/// people only know the colour: then the strength is left out.
class GymBand {
  const GymBand({
    required this.color,
    this.name,
    this.minKg,
    this.maxKg,
    this.count = 1,
  });

  /// Reads a stored band; `null` when it has no colour.
  static GymBand? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final color = json['color'];
    if (color is! String || !_hex.hasMatch(color)) return null;
    final name = json['name'];
    final min = _kg(json['minKg']);
    final max = _kg(json['maxKg']);
    final count = json['count'];
    return GymBand(
      color: color.toUpperCase(),
      name: name is String && name.trim().isNotEmpty ? name.trim() : null,
      minKg: min ?? max,
      maxKg: max ?? min,
      count: count is int ? count.clamp(1, maxBandCount) : 1,
    );
  }

  /// `#RRGGBB`, from [bandPalette] when picked in the app.
  final String color;

  /// What the lifter calls it: `Light`, `41 mm`. `null`: by its colour.
  final String? name;

  /// The least and most the band pulls, in kilograms; both `null` when
  /// not known, equal for a band known by one value.
  final double? minKg;
  final double? maxKg;
  final int count;

  /// The name of its colour on the palette, or `Band` for another colour.
  String get colourName => bandColourOf(color)?.name ?? 'Band';

  /// What the band is called where it is picked: its name, else its
  /// colour.
  String get label => name ?? colourName;

  bool get hasStrength => minKg != null;

  /// The middle of its range: what it is taken to pull where one number
  /// is needed. Estimated; `null` when not known.
  double? get midKg {
    final min = minKg;
    final max = maxKg;
    if (min == null || max == null) return null;
    return (min + max) / 2;
  }

  GymBand copyWith({
    String? color,
    String? Function()? name,
    double? Function()? minKg,
    double? Function()? maxKg,
    int? count,
  }) {
    final min = minKg == null ? this.minKg : minKg();
    final max = maxKg == null ? this.maxKg : maxKg();
    final named = name == null ? this.name : name()?.trim();
    return GymBand(
      color: color ?? this.color,
      name: named == null || named.isEmpty ? null : named,
      minKg: min == null || max == null ? min ?? max : (min < max ? min : max),
      maxKg: min == null || max == null ? max ?? min : (min < max ? max : min),
      count: (count ?? this.count).clamp(1, maxBandCount),
    );
  }

  Map<String, Object?> toJson() => {
    'color': color,
    'name': ?name,
    'minKg': ?minKg,
    'maxKg': ?maxKg,
    if (count != 1) 'count': count,
  };

  @override
  bool operator ==(Object other) =>
      other is GymBand &&
      other.color == color &&
      other.name == name &&
      other.minKg == minKg &&
      other.maxKg == maxKg &&
      other.count == count;

  @override
  int get hashCode => Object.hash(color, name, minKg, maxKg, count);
}

final _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

double? _kg(Object? value) => value is num && value.isFinite && value > 0
    ? (value * 1000).round() / 1000
    : null;

/// Reads a stored list of bands, lightest first as stored; anything that
/// is not a band is left out. `null` when nothing was stored.
List<GymBand>? bandsFromJson(Object? json) {
  if (json is! List<Object?>) return null;
  return [for (final entry in json) ?GymBand.fromJson(entry)];
}

/// The labels of [bands] as they are picked: each band's own, and where
/// two bands would read the same, the later ones numbered (`Red 2`), so a
/// logged set names one band.
List<String> bandLabels(List<GymBand> bands) {
  final seen = <String, int>{};
  return [
    for (final band in bands)
      switch (seen.update(
        band.label.toLowerCase(),
        (n) => n + 1,
        ifAbsent: () => 1,
      )) {
        1 => band.label,
        final n => '${band.label} $n',
      },
  ];
}

/// A common set of bands a lifter starts the list from, then edits.
enum BandStarter {
  /// Long loop bands sold for pull-up assistance and strength work, with
  /// the pull printed on them.
  powerBands,

  /// Small loop bands for the hips and warm-ups, known by colour only.
  miniBands,
}

/// The bands of [starter], lightest first.
List<GymBand> bandStarter(BandStarter starter) => switch (starter) {
  BandStarter.powerBands => const [
    GymBand(color: '#F9D648', minKg: 2, maxKg: 7),
    GymBand(color: '#D94141', minKg: 7, maxKg: 16),
    GymBand(color: '#2B2B2B', minKg: 11, maxKg: 27),
    GymBand(color: '#7B4FC4', minKg: 16, maxKg: 36),
    GymBand(color: '#3E9B4F', minKg: 23, maxKg: 54),
    GymBand(color: '#3C6FD1', minKg: 30, maxKg: 68),
  ],
  BandStarter.miniBands => const [
    GymBand(color: '#F9D648'),
    GymBand(color: '#D94141'),
    GymBand(color: '#3E9B4F'),
    GymBand(color: '#3C6FD1'),
    GymBand(color: '#2B2B2B'),
  ],
};
