/// What a cardio session is logged with, besides the time it took.
enum CardioMetric {
  duration,
  distance,

  /// Time per kilometre (running, walking) or per 500 m (rowing, ski erg).
  pace,

  /// Kilometres or miles per hour (bikes, elliptical).
  speed,

  /// Treadmill grade, in percent.
  incline,

  /// A machine's resistance or level.
  level,

  /// Steps or revolutions per minute.
  cadence,

  /// Strokes per minute on a rower or ski erg.
  strokeRate,

  /// Average heart rate, beats per minute.
  heartRate,

  /// Optional: what the machine or a watch says.
  calories,

  /// Metres climbed over a ride or a hike.
  elevation,

  /// A swimming pool's length in metres.
  poolLength,

  /// Lengths swum.
  laps,

  /// The swimming stroke used most.
  stroke,

  /// How hard it felt, 1 to 10: what a session without a pace or a
  /// machine is judged by.
  effort,
}

/// How a pace is read for a modality.
enum PaceStyle {
  /// Time per kilometre or mile.
  perDistance,

  /// Time per 500 m, as rowers and ski ergs show it.
  per500m,

  /// Time per 100 m, as swimmers count it.
  per100m,

  /// Speed, not pace: kilometres or miles per hour.
  speed,

  /// Neither: the session is judged by time and effort alone.
  none,
}

/// A way to do cardio. The [id] is stable: it is stored in settings and
/// sent to the server. What a session of it does to the muscles, and so
/// how much it takes out of the legs (`legLoad`), is in one table:
/// `cardioMuscleProfile` (cardio_muscles.dart).
enum CardioModality {
  outdoorRun('run', CardioMetric.pace, PaceStyle.perDistance),
  treadmill('treadmill', CardioMetric.incline, PaceStyle.perDistance),
  rowing('rowing', CardioMetric.strokeRate, PaceStyle.per500m),
  bike('bike', CardioMetric.cadence, PaceStyle.speed),
  airBike('air-bike', CardioMetric.level, PaceStyle.none),
  elliptical('elliptical', CardioMetric.level, PaceStyle.speed),
  stairClimber('stairs', CardioMetric.level, PaceStyle.none),
  skiErg('ski-erg', CardioMetric.strokeRate, PaceStyle.per500m),
  jumpRope('jump-rope', CardioMetric.cadence, PaceStyle.none),
  walk('walk', CardioMetric.incline, PaceStyle.perDistance),
  swim('swim', CardioMetric.stroke, PaceStyle.per100m),
  outdoorCycle('cycle', CardioMetric.elevation, PaceStyle.speed),
  hike('hike', CardioMetric.elevation, PaceStyle.none),

  /// Any sport the lifter names (football, tennis, yoga, climbing):
  /// logged by time and effort, never suggested.
  other('other', CardioMetric.effort, PaceStyle.none);

  const CardioModality(this.id, this._own, this.paceStyle);

  final String id;

  /// The metric that sets this modality apart (incline for a treadmill,
  /// stroke rate for a rower).
  final CardioMetric _own;
  final PaceStyle paceStyle;

  bool get isRunning => this == outdoorRun || this == treadmill;

  /// Done outside: needs no equipment at all.
  bool get isOutdoors =>
      this == outdoorRun ||
      this == walk ||
      this == outdoorCycle ||
      this == hike;

  /// An outing of its own rather than gym cardio: never a block after
  /// lifting, and suggested only when the lifter prefers it.
  bool get isOuting =>
      this == swim || this == outdoorCycle || this == hike || this == other;

  /// The app plans sessions of it; another activity is only logged.
  bool get isSuggested => this != other;

  /// Covers a distance worth logging.
  bool get hasDistance =>
      this == hike || (paceStyle != PaceStyle.none || this == airBike);

  /// What the lifter can log for a session of it.
  List<CardioMetric> get metrics => {
    CardioMetric.duration,
    if (hasDistance) CardioMetric.distance,
    if (paceStyle == PaceStyle.speed)
      CardioMetric.speed
    else if (paceStyle != PaceStyle.none)
      CardioMetric.pace,
    if (this == swim) ...[CardioMetric.poolLength, CardioMetric.laps],
    if (this == hike) CardioMetric.elevation,
    if (_own != CardioMetric.pace) _own,
    if (this == bike || this == rowing) CardioMetric.level,
    if (this == outdoorRun || this == treadmill || this == outdoorCycle)
      CardioMetric.cadence,
    CardioMetric.heartRate,
    CardioMetric.calories,
  }.toList();

  static CardioModality? ofId(String? id) {
    for (final modality in values) {
      if (modality.id == id) return modality;
    }
    return null;
  }
}
