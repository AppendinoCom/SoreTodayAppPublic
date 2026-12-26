import 'package:collection/collection.dart';

/// The stroke a swim was done with, mostly.
enum SwimStroke {
  freestyle,
  breaststroke,
  backstroke,
  butterfly,

  /// Several strokes, as in a medley.
  mixed;

  static SwimStroke? ofName(Object? name) {
    for (final stroke in values) {
      if (stroke.name == name) return stroke;
    }
    return null;
  }
}

/// What a cardio set or segment was done at, besides its time and
/// distance: what a machine or a watch shows, and for swims, rides and
/// other sports what the lifter knows of them. Every value is optional.
class CardioMetrics {
  const CardioMetrics({
    this.incline,
    this.level,
    this.cadence,
    this.heartRate,
    this.calories,
    this.elevation,
    this.poolLength,
    this.laps,
    this.stroke,
    this.effort,
    this.splits,
    this.splitMeters,
    this.zoneSeconds,
    this.maxHeartRate,
  });

  /// `null` for a value that is not a JSON object or holds nothing.
  static CardioMetrics? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final metrics = CardioMetrics(
      incline: (json['incline'] as num?)?.toDouble(),
      level: (json['level'] as num?)?.toDouble(),
      cadence: (json['cadence'] as num?)?.round(),
      heartRate: (json['hr'] as num?)?.round(),
      calories: (json['kcal'] as num?)?.round(),
      elevation: (json['elev'] as num?)?.round(),
      poolLength: (json['pool'] as num?)?.round(),
      laps: (json['laps'] as num?)?.round(),
      stroke: SwimStroke.ofName(json['stroke']),
      effort: (json['effort'] as num?)?.round(),
      splits: switch (json['splits']) {
        final List<Object?> list => [
          for (final value in list)
            if (value is num) value.round(),
        ],
        _ => null,
      },
      splitMeters: (json['splitM'] as num?)?.round(),
      zoneSeconds: switch (json['zones']) {
        final List<Object?> list when list.length == 5 => [
          for (final value in list) value is num ? value.round() : 0,
        ],
        _ => null,
      },
      maxHeartRate: (json['hrMax'] as num?)?.round(),
    );
    return metrics.isEmpty ? null : metrics;
  }

  /// Treadmill grade in percent.
  final double? incline;

  /// Resistance, damper or level of a machine.
  final double? level;

  /// Steps, revolutions or strokes per minute.
  final int? cadence;

  /// Average heart rate, beats per minute.
  final int? heartRate;
  final int? calories;

  /// Metres climbed on a ride or a hike.
  final int? elevation;

  /// The pool's length in metres (25, 50).
  final int? poolLength;

  /// Lengths of the pool swum.
  final int? laps;
  final SwimStroke? stroke;

  /// How hard it felt, 1 to 10.
  final int? effort;

  /// Moving seconds of each split of a GPS-recorded outing, in order; the
  /// last one may be partial (what is left of the distance).
  final List<int>? splits;

  /// The length of a split, metres: 1000, or 1609 for miles.
  final int? splitMeters;

  /// Seconds in heart-rate zones 1 to 5 (docs/WATCH_APP.md §4).
  final List<int>? zoneSeconds;

  /// The highest heart rate of the set.
  final int? maxHeartRate;

  bool get isEmpty => toJson().isEmpty;

  Map<String, Object?> toJson() => {
    'incline': ?incline,
    'level': ?level,
    'cadence': ?cadence,
    'hr': ?heartRate,
    'kcal': ?calories,
    'elev': ?elevation,
    'pool': ?poolLength,
    'laps': ?laps,
    'stroke': ?stroke?.name,
    'effort': ?effort,
    'splits': ?splits,
    'splitM': ?splitMeters,
    'zones': ?zoneSeconds,
    'hrMax': ?maxHeartRate,
  };

  @override
  bool operator ==(Object other) =>
      other is CardioMetrics &&
      other.incline == incline &&
      other.level == level &&
      other.cadence == cadence &&
      other.heartRate == heartRate &&
      other.calories == calories &&
      other.elevation == elevation &&
      other.poolLength == poolLength &&
      other.laps == laps &&
      other.stroke == stroke &&
      other.effort == effort &&
      const ListEquality<int>().equals(other.splits, splits) &&
      other.splitMeters == splitMeters &&
      const ListEquality<int>().equals(other.zoneSeconds, zoneSeconds) &&
      other.maxHeartRate == maxHeartRate;

  @override
  int get hashCode => Object.hash(
    incline,
    level,
    cadence,
    heartRate,
    calories,
    elevation,
    poolLength,
    laps,
    stroke,
    effort,
    Object.hashAll(splits ?? const []),
    splitMeters,
    Object.hashAll(zoneSeconds ?? const []),
    maxHeartRate,
  );
}

/// The distance [laps] lengths of a [poolLength] pool make, in metres;
/// `null` unless both are known.
int? swumMeters({int? poolLength, int? laps}) =>
    poolLength == null || laps == null || poolLength <= 0 || laps <= 0
    ? null
    : poolLength * laps;

/// [metrics] laid over what [old] holds: a value given wins, one left out
/// stays as it was.
CardioMetrics? mergeMetrics(CardioMetrics? old, CardioMetrics metrics) {
  final merged = CardioMetrics(
    incline: metrics.incline ?? old?.incline,
    level: metrics.level ?? old?.level,
    cadence: metrics.cadence ?? old?.cadence,
    heartRate: metrics.heartRate ?? old?.heartRate,
    calories: metrics.calories ?? old?.calories,
    elevation: metrics.elevation ?? old?.elevation,
    poolLength: metrics.poolLength ?? old?.poolLength,
    laps: metrics.laps ?? old?.laps,
    stroke: metrics.stroke ?? old?.stroke,
    effort: metrics.effort ?? old?.effort,
    splits: metrics.splits ?? old?.splits,
    splitMeters: metrics.splitMeters ?? old?.splitMeters,
    zoneSeconds: metrics.zoneSeconds ?? old?.zoneSeconds,
    maxHeartRate: metrics.maxHeartRate ?? old?.maxHeartRate,
  );
  return merged.isEmpty ? null : merged;
}

/// [metrics] without the heart rate: its average, its maximum and the time
/// in each zone. A typed average goes too, for it cannot be told from a
/// measured one; calories stay, for they are only ever typed.
CardioMetrics? withoutHeart(CardioMetrics? metrics) => CardioMetrics.fromJson({
  for (final MapEntry(:key, :value) in (metrics?.toJson() ?? const {}).entries)
    if (!_heartKeys.contains(key)) key: value,
});

/// [metrics] with the heart rate of [other], when they have none.
CardioMetrics? withHeartOf(CardioMetrics? metrics, CardioMetrics? other) {
  final json = metrics?.toJson() ?? const <String, Object?>{};
  if (other == null || _heartKeys.any(json.containsKey)) return metrics;
  return CardioMetrics.fromJson({
    ...json,
    for (final MapEntry(:key, :value) in other.toJson().entries)
      if (_heartKeys.contains(key)) key: value,
  });
}

const _heartKeys = {'hr', 'hrMax', 'zones'};

/// What each of [count] sets takes of [metrics] entered for a whole
/// session: the averages and settings (incline, level, cadence, heart
/// rate, pool, stroke, effort) go on every set; the totals (calories,
/// metres climbed, laps) only on the last.
List<CardioMetrics> spreadOverSession(CardioMetrics metrics, int count) => [
  for (var i = 0; i < count; i++)
    CardioMetrics(
      incline: metrics.incline,
      level: metrics.level,
      cadence: metrics.cadence,
      heartRate: metrics.heartRate,
      poolLength: metrics.poolLength,
      stroke: metrics.stroke,
      effort: metrics.effort,
      calories: i == count - 1 ? metrics.calories : null,
      elevation: i == count - 1 ? metrics.elevation : null,
      laps: i == count - 1 ? metrics.laps : null,
    ),
];
