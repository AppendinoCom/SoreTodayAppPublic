/// What the watch measures right now during a cardio session, sent a few
/// times a second over the live channel (docs/watch/protocol.md, `live`);
/// never queued: a reading that does not arrive is simply replaced.
class WatchLive {
  const WatchLive({
    required this.workoutId,
    required this.at,
    this.exerciseKey,
    this.heartRate,
    this.zone,
    this.targetZone,
    this.source,
    this.segment,
    this.segments,
    this.title,
    this.secondsLeft,
    this.metersLeft,
    this.meters,
    this.pace,
    this.elapsed,
    this.isPaused = false,
    this.isEstimate = false,
    this.average,
    this.zoneSeconds,
  });

  /// `null` when [json] is not a live reading.
  static WatchLive? fromJson(Map<String, Object?> json) {
    final workoutId = json['workoutId'];
    final at = DateTime.tryParse(json['at'] as String? ?? '');
    if (workoutId is! String || at == null) return null;
    int? integer(String key) => (json[key] as num?)?.round();
    return WatchLive(
      workoutId: workoutId,
      at: at,
      exerciseKey: json['exerciseKey'] as String?,
      heartRate: integer('hr'),
      zone: integer('zone'),
      targetZone: integer('targetZone'),
      source: json['source'] as String?,
      segment: integer('segment'),
      segments: integer('segments'),
      title: json['title'] as String?,
      secondsLeft: integer('left'),
      metersLeft: (json['metersLeft'] as num?)?.toDouble(),
      meters: (json['meters'] as num?)?.toDouble(),
      pace: (json['pace'] as num?)?.toDouble(),
      elapsed: integer('elapsed'),
      isPaused: json['paused'] == true,
      isEstimate: json['estimate'] == true,
      average: integer('avg'),
      zoneSeconds: switch (json['zoneSeconds']) {
        final List<Object?> list when list.length == 5 => [
          for (final v in list) v is num ? v.round() : 0,
        ],
        _ => null,
      },
    );
  }

  final String workoutId;
  final DateTime at;
  final String? exerciseKey;
  final int? heartRate;

  /// Zone 1–5 of [heartRate] and the segment's target zone.
  final int? zone;
  final int? targetZone;

  /// Where the heart rate comes from: `Apple Watch`, a strap's name.
  final String? source;

  /// The segment on, counted from 1, of [segments].
  final int? segment;
  final int? segments;

  /// The segment's name: `Warm-up`, `Work`…
  final String? title;
  final int? secondsLeft;
  final double? metersLeft;
  final double? meters;

  /// Seconds per km.
  final double? pace;
  final int? elapsed;
  final bool isPaused;

  /// Distance and pace are the watch's own estimate (indoors).
  final bool isEstimate;

  /// The session's average heart rate so far, as the watch counts it.
  final int? average;

  /// Seconds in zones 1–5 so far, as the watch counts them.
  final List<int>? zoneSeconds;

  /// Whether this reading is recent enough to show at [now].
  bool isFreshAt(DateTime now) => now.difference(at).inSeconds.abs() <= 15;
}

/// What the phone asks the watch's cardio session to do (P1).
enum WatchControl { nextSegment, pause, resume, end }
