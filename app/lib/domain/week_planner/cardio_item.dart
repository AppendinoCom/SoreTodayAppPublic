import '../cardio/cardio_load.dart';
import '../cardio/cardio_modality.dart';
import '../cardio/cardio_segment.dart';
import '../cardio/cardio_session.dart';
import 'activity_plan.dart';

/// The cardio side of a planned session.
class CardioItem {
  const CardioItem({
    required this.type,
    required this.modality,
    this.zone,
    this.afterLifting = false,
    this.segments = const [],
  });

  /// `null` when what was stored is not known to this version.
  static CardioItem? fromJson(Map<String, Object?> json) {
    final type = CardioSessionType.ofName(json['type'] as String?);
    final modality = CardioModality.ofId(json['modality'] as String?);
    if (type == null || modality == null) return null;
    return CardioItem(
      type: type,
      modality: modality,
      zone: (json['zone'] as num?)?.toInt(),
      afterLifting: json['afterLifting'] as bool? ?? false,
      segments: switch (json['segments']) {
        final List<Object?> parts => [
          for (final part in parts.whereType<Map<Object?, Object?>>())
            CardioSegment.fromJson(part.cast<String, Object?>()),
        ],
        _ => const [],
      },
    );
  }

  final CardioSessionType type;
  final CardioModality modality;

  /// The heart-rate zone most of it is done in, 1 to 5; `null` unknown.
  final int? zone;

  /// A short block right after the lifting of its day, part of that
  /// day's lifting rather than a session of its own.
  final bool afterLifting;

  /// The parts of a session the lifter built from blocks, in their order,
  /// as the slot of a routine keeps them; empty for one the app shapes
  /// itself when it starts.
  final List<CardioSegment> segments;

  bool get isHard => type.isHard;

  /// The session built from blocks; `null` without them.
  CardioSession? get built => segments.isEmpty
      ? null
      : CardioSession(type: type, modality: modality, segments: segments);

  CardioItem copyWith({CardioModality? modality}) => CardioItem(
    type: type,
    modality: modality ?? this.modality,
    zone: zone,
    afterLifting: afterLifting,
    segments: segments,
  );

  Map<String, Object?> toJson() => {
    'type': type.name,
    'modality': modality.id,
    'zone': ?zone,
    if (afterLifting) 'afterLifting': true,
    if (segments.isNotEmpty)
      'segments': [for (final part in segments) part.toJson()],
  };
}

/// The cardio session an [activity] starts as: on its modality, easy
/// when easy, long from an hour (its distance counted at an easy pace,
/// `CardioDose.minutes`), tempo when hard. `null` for lifting, a rest day
/// or a hard day of anything.
CardioItem? activityCardio(ActivityPlan activity, int? minutes) {
  final modality = activity.cardioModality;
  if (modality == null) return null;
  final known = minutes != null || activity.distanceKm != null;
  final long =
      known &&
      CardioDose.planned(
            modality: modality,
            intensity: CardioIntensity.ofZone(activity.effort.zone),
            minutes: minutes,
            km: activity.distanceKm,
          ).minutes >=
          longActivityMinutes;
  return CardioItem(
    modality: modality,
    type: switch (activity.effort) {
      Effort.hard => CardioSessionType.tempo,
      _ when long => CardioSessionType.long,
      _ => CardioSessionType.easy,
    },
  );
}

/// From this many minutes an easy or moderate activity is the long one.
const longActivityMinutes = 60;
