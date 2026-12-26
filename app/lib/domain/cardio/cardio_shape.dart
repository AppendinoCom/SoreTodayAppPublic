import 'cardio_modality.dart';

/// One kind of cardio the lifter does in a week: a short block after
/// lifting, or a session of its own on a day without lifting. Off, it
/// keeps its length and activity for when it is turned on again.
class CardioShape {
  const CardioShape({this.on = false, required this.minutes, this.activity});

  /// Reads a stored shape; [fallback] for what is missing.
  factory CardioShape.fromJson(
    Object? json, {
    required CardioShape fallback,
    required ({int min, int max}) range,
  }) {
    if (json is! Map<String, Object?>) return fallback;
    final minutes = (json['minutes'] as num?)?.round() ?? fallback.minutes;
    return CardioShape(
      on: json['on'] as bool? ?? fallback.on,
      minutes: minutes.clamp(range.min, range.max),
      activity: CardioModality.ofId(json['activity'] as String?),
    );
  }

  final bool on;

  /// How long one is.
  final int minutes;

  /// What it is done on by preference; `null` is any.
  final CardioModality? activity;

  CardioShape copyWith({
    bool? on,
    int? minutes,
    CardioModality? Function()? activity,
  }) => CardioShape(
    on: on ?? this.on,
    minutes: minutes ?? this.minutes,
    activity: activity == null ? this.activity : activity(),
  );

  Map<String, Object?> toJson() => {
    'on': on,
    'minutes': minutes,
    'activity': ?activity?.id,
  };

  @override
  bool operator ==(Object other) =>
      other is CardioShape &&
      other.on == on &&
      other.minutes == minutes &&
      other.activity == activity;

  @override
  int get hashCode => Object.hash(on, minutes, activity);
}

/// Minutes of a block after lifting: about 10 to 20, at most 30.
const afterLiftingRange = (min: 5, max: 30);

/// Minutes of a session of its own: about 30 to 60.
const standaloneRange = (min: 20, max: 120);

/// Minutes of the weekly target, in steps of [weeklyStep].
const weeklyRange = (min: 0, max: 600);
const weeklyStep = 10;
