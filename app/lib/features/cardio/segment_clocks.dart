import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/cardio/cardio_clock_sync.dart';
import '../../domain/cardio/cardio_segment.dart';
import '../../domain/cardio/segment_clock.dart';

/// The segment timers of structured cardio sessions on the workout
/// screen, by `workoutId/exercise key`. Kept outside the cards, so a timer
/// runs on while its card is closed or scrolled away, and kept on the
/// phone (device-only setting [cardioClocksKey]), so a session survives
/// the app being ended. The same clock goes to the watch in every state
/// (docs/watch/protocol.md, `clock`): one session time for both.
final segmentClocksProvider =
    NotifierProvider<SegmentClocks, Map<String, SegmentClock>>(
      SegmentClocks.new,
    );

class SegmentClocks extends Notifier<Map<String, SegmentClock>> {
  /// Kept clocks not yet matched with their segments, as stored.
  Map<String, Object?> _stored = const {};

  @override
  Map<String, SegmentClock> build() {
    unawaited(_load());
    return const {};
  }

  DateTime get _now => ref.read(clockProvider)();

  Future<void> _load() async {
    final all = await ref.read(settingsRepositoryProvider).all();
    final raw = all[cardioClocksKey];
    if (raw is! Map<String, Object?>) return;
    _stored = keptClocks(raw, _now);
    state = {
      for (final MapEntry(:key, :value) in _stored.entries)
        if (!state.containsKey(key)) key: ?_placeholder(value),
      ...state,
    };
  }

  /// A kept clock before its card gave its segments: enough for the watch,
  /// which needs only the times and the count.
  SegmentClock? _placeholder(Object? json) {
    final count = (json is Map<String, Object?> ? json['segments'] : null);
    if (count is! int || count <= 0) return null;
    return SegmentClock.fromJson(
      json,
      List.filled(
        count,
        const CardioSegment(
          target: CardioTarget(kind: SegmentKind.steady, effort: 5),
        ),
      ),
    );
  }

  /// The clock under [key] running [segments], a fresh one when there is
  /// none or the plan changed.
  SegmentClock of(String key, List<CardioSegment> segments) {
    final clock = state[key];
    if (clock == null || clock.segments.length != segments.length) {
      return SegmentClock(segments);
    }
    return SegmentClock.fromJson(clock.toJson(), segments) ?? clock;
  }

  void _put(String key, SegmentClock clock) {
    state = {...state, key: clock};
    unawaited(_save());
  }

  Future<void> _save() => ref
      .read(settingsRepositoryProvider)
      .put(
        cardioClocksKey,
        keptClocks({
          for (final MapEntry(:key, :value) in state.entries)
            if (value.isStarted) key: value.toJson(),
        }, _now),
      );

  void start(String key, List<CardioSegment> segments) =>
      _put(key, of(key, segments).start(_now));

  void pause(String key, List<CardioSegment> segments) =>
      _put(key, of(key, segments).settle(_now).pause(_now));

  void resume(String key, List<CardioSegment> segments) =>
      _put(key, of(key, segments).resume(_now));

  void skip(String key, List<CardioSegment> segments) =>
      _put(key, of(key, segments).settle(_now).skip(_now));

  /// Starts the segment on over; gives back what takes that back (Undo).
  void Function() restart(String key, List<CardioSegment> segments) {
    final before = of(key, segments).settle(_now);
    _put(key, before.restart(_now));
    return () => _put(
      key,
      of(key, segments).undoRestart(before.index, before.segmentStart, _now),
    );
  }

  /// Ends the whole session now (Finish).
  void end(String key, List<CardioSegment> segments) =>
      _put(key, of(key, segments).end(_now));

  /// What the lifter did on the watch at [at] (`cardioControl`).
  void apply(
    String key,
    List<CardioSegment> segments,
    CardioAction action,
    DateTime at, {
    int? segment,
  }) {
    final before = of(key, segments);
    final after = applyCardioAction(before, action, at, segment: segment);
    if (!identical(after, before)) _put(key, after);
  }

  /// Ends the timed segments that are over; gives back the clock.
  SegmentClock settle(String key, List<CardioSegment> segments) {
    final before = of(key, segments);
    final after = before.settle(_now);
    if (after.index != before.index) _put(key, after);
    return after;
  }

  void reset(String key) {
    state = {...state}..remove(key);
    unawaited(_save());
  }
}
