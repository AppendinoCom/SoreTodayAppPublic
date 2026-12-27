import 'cardio_segment.dart';

/// The timer of a structured session: which segment is on, how long it has
/// left and how long each finished one took. A segment with a time ends
/// by itself; one with only a distance ends when the lifter says so.
/// Immutable: every step gives a new clock. Time is passed in.
class SegmentClock {
  const SegmentClock(
    this.segments, {
    this.startedAt,
    this.pausedAt,
    this.pausedSeconds = 0,
    this.index = 0,
    this.segmentStart = 0,
    this.done = const [],
    this.changedAt,
  });

  /// The clock as [toJson] wrote it, for the segments of the session;
  /// `null` when unreadable.
  static SegmentClock? fromJson(Object? json, List<CardioSegment> segments) {
    if (json is! Map<String, Object?>) return null;
    DateTime? date(String key) => DateTime.tryParse(json[key] as String? ?? '');
    int number(String key) => (json[key] as num?)?.round() ?? 0;
    final done = (json['done'] as List<Object?>? ?? const [])
        .whereType<num>()
        .map((n) => n.round())
        .toList();
    return SegmentClock(
      segments,
      startedAt: date('startedAt'),
      pausedAt: date('pausedAt'),
      pausedSeconds: number('paused'),
      index: number('index').clamp(0, segments.length),
      segmentStart: number('segmentStart'),
      done: done,
      changedAt: date('changedAt'),
    );
  }

  final List<CardioSegment> segments;
  final DateTime? startedAt;
  final DateTime? pausedAt;

  /// Seconds spent paused before [pausedAt].
  final int pausedSeconds;

  /// The segment on; [segments.length] once all are done.
  final int index;

  /// Running seconds at which the current segment began.
  final int segmentStart;

  /// How many seconds each finished segment took, in order.
  final List<int> done;

  /// When the lifter last changed it (started, paused, resumed, skipped or
  /// restarted a segment, or ended it) on the phone or the watch: a change
  /// made before it is an old one.
  final DateTime? changedAt;

  bool get isStarted => startedAt != null;
  bool get isPaused => pausedAt != null;
  bool get isFinished => index >= segments.length;
  bool get isRunning => isStarted && !isPaused && !isFinished;

  CardioSegment? get current => isFinished ? null : segments[index];
  CardioSegment? get next =>
      index + 1 < segments.length ? segments[index + 1] : null;

  /// Seconds run since the start, pauses left out.
  int elapsed(DateTime now) {
    final start = startedAt;
    if (start == null) return 0;
    final end = pausedAt ?? now;
    return end.difference(start).inSeconds - pausedSeconds;
  }

  /// Seconds into the current segment.
  int inSegment(DateTime now) => elapsed(now) - segmentStart;

  /// Seconds left of the current segment; `null` for one by distance.
  int? left(DateTime now) {
    final seconds = current?.seconds;
    return seconds == null ? null : seconds - inSegment(now);
  }

  SegmentClock _copy({
    DateTime? Function()? startedAt,
    DateTime? Function()? pausedAt,
    int? pausedSeconds,
    int? index,
    int? segmentStart,
    List<int>? done,
    DateTime? changedAt,
  }) => SegmentClock(
    segments,
    startedAt: startedAt == null ? this.startedAt : startedAt(),
    pausedAt: pausedAt == null ? this.pausedAt : pausedAt(),
    pausedSeconds: pausedSeconds ?? this.pausedSeconds,
    index: index ?? this.index,
    segmentStart: segmentStart ?? this.segmentStart,
    done: done ?? this.done,
    changedAt: changedAt ?? this.changedAt,
  );

  SegmentClock start(DateTime now) =>
      isStarted ? this : _copy(startedAt: () => now, changedAt: now);

  SegmentClock pause(DateTime now) =>
      isRunning ? _copy(pausedAt: () => now, changedAt: now) : this;

  SegmentClock resume(DateTime now) {
    final paused = pausedAt;
    if (paused == null || isFinished) return this;
    return _copy(
      pausedAt: () => null,
      pausedSeconds: pausedSeconds + now.difference(paused).inSeconds,
      changedAt: now,
    );
  }

  /// Ends the current segment now and goes on to the next.
  SegmentClock skip(DateTime now) {
    if (!isStarted || isFinished) return this;
    final at = elapsed(now);
    return _copy(
      index: index + 1,
      segmentStart: at,
      done: [...done, at - segmentStart],
      changedAt: now,
    );
  }

  /// Starts the current segment over: it has its whole length left again,
  /// paused or running as it was. The session's own time runs on.
  SegmentClock restart(DateTime now) => !isStarted || isFinished
      ? this
      : _copy(segmentStart: elapsed(now), changedAt: now);

  /// Takes back a [restart] of the segment [index], which had begun at
  /// [segmentStart]; a clock on another segment by now stays as it is.
  SegmentClock undoRestart(int index, int segmentStart, DateTime now) =>
      isFinished || this.index != index
      ? this
      : _copy(segmentStart: segmentStart, changedAt: now);

  /// Ends the session now: the current segment counts as done, the ones
  /// after it are not reached. A paused clock ends where it was paused.
  SegmentClock end(DateTime now) {
    if (!isStarted || isFinished) return this;
    final settled = settle(now);
    if (settled.isFinished) return settled._copy(changedAt: now);
    final at = settled.elapsed(now);
    return settled._copy(
      index: segments.length,
      segmentStart: at,
      done: [...settled.done, at - settled.segmentStart],
      changedAt: now,
    );
  }

  /// The clock as the app keeps it and the watch reads it
  /// (docs/watch/protocol.md, `clock`).
  Map<String, Object?> toJson() => {
    'startedAt': ?startedAt?.toUtc().toIso8601String(),
    'pausedAt': ?pausedAt?.toUtc().toIso8601String(),
    'paused': pausedSeconds,
    'index': index,
    'segments': segments.length,
    'segmentStart': segmentStart,
    'done': done,
    'changedAt': ?changedAt?.toUtc().toIso8601String(),
  };

  /// Ends every timed segment whose time is up by [now], each at its own
  /// planned length, so a clock looked at late still lands right.
  SegmentClock settle(DateTime now) {
    var clock = this;
    final at = elapsed(now);
    while (clock.isRunning) {
      final seconds = clock.current!.seconds;
      if (seconds == null || at - clock.segmentStart < seconds) break;
      clock = clock._copy(
        index: clock.index + 1,
        segmentStart: clock.segmentStart + seconds,
        done: [...clock.done, seconds],
      );
    }
    return clock;
  }
}
