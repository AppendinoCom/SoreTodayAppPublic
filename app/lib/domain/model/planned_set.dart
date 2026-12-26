import '../cardio/cardio_segment.dart';
import 'percent_target.dart';
import 'rep_target.dart';

export 'percent_target.dart';

/// What kind of set a plan row is. A superset of what Hevy offers
/// (warm-up, normal, drop, failure) plus the SoreToday set extensions.
enum SetType {
  warmup,
  working,

  /// Same set continued with less weight ([PlannedSet.weightChange]).
  drop,

  /// Same set continued in a shortened range of motion ([PlannedSet.rom]).
  partial,

  /// Static hold after the set ([PlannedSet.holdSeconds]).
  hold,

  /// Short rest, few reps, repeated ([PlannedSet.allowExtraSets]).
  myoRep,

  /// Any other set extension, described by its attributes.
  extension;

  static SetType fromJson(String? name) =>
      name == null ? SetType.working : SetType.values.byName(name);
}

/// The load of a first warm-up set: the bar without plates. A file says it
/// in these words ([PlannedSet.intensity]).
const emptyBar = 'empty bar';

/// One planned set of a slot: what to do, how hard and how long to rest.
///
/// Every attribute is optional; a plain "3 x 8-10" routine only sets [reps].
class PlannedSet {
  const PlannedSet({
    this.type = SetType.working,
    this.reps,
    this.rir,
    this.percent,
    this.restSeconds,
    this.intensity,
    this.weightChange,
    this.holdSeconds,
    this.holdPosition,
    this.rom,
    this.tempo,
    this.allowExtraSets,
    this.positionChange,
    this.technique,
    this.seconds,
    this.meters,
    this.cardio,
  });

  factory PlannedSet.fromJson(Map<String, Object?> json) => PlannedSet(
    type: SetType.fromJson(json['type'] as String?),
    reps: json['reps'] == null
        ? null
        : RepTarget.parse(json['reps']! as String),
    rir: json['rir'] as num?,
    percent: PercentTarget.fromJson(json['percent']),
    restSeconds: json['rest'] as int?,
    intensity: json['intensity'] as String?,
    weightChange: json['weightChange'] as String?,
    holdSeconds: json['holdSeconds'] as int?,
    holdPosition: json['holdPosition'] as String?,
    rom: json['rom'] as String?,
    tempo: json['tempo'] as String?,
    allowExtraSets: json['allowExtraSets'] as bool?,
    positionChange: json['positionChange'] as String?,
    technique: json['technique'] as String?,
    seconds: json['seconds'] as int?,
    meters: json['meters'] as num?,
    cardio: json['cardio'] == null
        ? null
        : CardioTarget.fromJson(json['cardio']! as Map<String, Object?>),
  );

  final SetType type;
  final RepTarget? reps;

  /// Target reps in reserve (0 = to failure). RPE is shown as `10 - rir`.
  final num? rir;

  /// The load as a percentage of a one-rep max, the slot's exercise's or
  /// that of `Slot.percentOf`. A set may have this and a [rir]. What it
  /// comes to in kilograms: `PercentLoad`.
  final PercentTarget? percent;

  /// Rest after this set.
  final int? restSeconds;

  /// Warm-up load hint: `light`, `moderate`, `heavy` or [emptyBar].
  final String? intensity;

  /// Load relative to the previous set, e.g. `-25%`.
  final String? weightChange;
  final int? holdSeconds;
  final String? holdPosition;

  /// Range of motion, e.g. `partial-stretched`.
  final String? rom;

  /// Eccentric-pause-concentric-pause, e.g. `3-1-1-0`.
  final String? tempo;
  final bool? allowExtraSets;
  final String? positionChange;

  /// Free-form technique tag of a set extension.
  final String? technique;

  /// Target time of a set logged by distance (`SetInputMode.distance`).
  /// An exercise logged by time alone keeps its target in [reps].
  final int? seconds;

  /// Target distance in metres of a set logged by distance.
  final num? meters;

  /// The part this set plays in a structured cardio session and how hard
  /// it is meant to be; `null` for any other set.
  final CardioTarget? cardio;

  Map<String, Object?> toJson() => {
    if (type != SetType.working) 'type': type.name,
    'reps': ?reps?.toJson(),
    'rir': ?rir,
    'percent': ?percent?.toJson(),
    'rest': ?restSeconds,
    'intensity': ?intensity,
    'weightChange': ?weightChange,
    'holdSeconds': ?holdSeconds,
    'holdPosition': ?holdPosition,
    'rom': ?rom,
    'tempo': ?tempo,
    'allowExtraSets': ?allowExtraSets,
    'positionChange': ?positionChange,
    'technique': ?technique,
    'seconds': ?seconds,
    'meters': ?meters,
    'cardio': ?cardio?.toJson(),
  };
}
