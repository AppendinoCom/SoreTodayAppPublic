import '../heart_rate/heart_rate_choice.dart';
import 'watch_live.dart';

/// The watch's own heart rate during any part of a workout, strength
/// included (docs/watch/protocol.md, `heart`): never a strap's reading,
/// the phone has that itself. Sent at most every 2 seconds, never queued.
class WatchHeart {
  const WatchHeart({
    required this.workoutId,
    required this.bpm,
    required this.at,
  });

  /// `null` when [json] is not a heart reading.
  static WatchHeart? fromJson(Map<String, Object?> json) {
    final workoutId = json['workoutId'];
    final at = DateTime.tryParse(json['at'] as String? ?? '');
    final bpm = json['hr'];
    if (workoutId is! String || at == null || bpm is! num) return null;
    return WatchHeart(workoutId: workoutId, bpm: bpm.round(), at: at);
  }

  final String workoutId;
  final int bpm;
  final DateTime at;
}

/// The watch's latest heart reading of the workout [workoutId]: the newer
/// of its own sensor's ([own]) and a cardio session's live one ([live]);
/// `null` when neither is of this workout. Freshness is the caller's.
HeartReading? watchHeartReading({
  required String workoutId,
  WatchHeart? own,
  WatchLive? live,
}) {
  final fromOwn = own == null || own.workoutId != workoutId
      ? null
      : (bpm: own.bpm, source: watchHeartSource, at: own.at);
  final liveBpm = live?.heartRate;
  final fromLive =
      live == null || live.workoutId != workoutId || liveBpm == null
      ? null
      : (bpm: liveBpm, source: live.source ?? watchHeartSource, at: live.at);
  if (fromOwn == null) return fromLive;
  if (fromLive == null) return fromOwn;
  return fromLive.at.isAfter(fromOwn.at) ? fromLive : fromOwn;
}

/// What the watch's own sensor is called as a heart-rate source.
const watchHeartSource = 'Apple Watch';
