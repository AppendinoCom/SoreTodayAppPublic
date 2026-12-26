import 'dart:math' as math;

import '../library/muscles.dart';
import 'cardio_intensity.dart';
import 'cardio_modality.dart';
import 'cardio_muscles.dart';

export 'cardio_intensity.dart';

/// Minutes at a moderate effort (zone 3, comfortably hard) that tire the
/// muscles doing the work as much as one hard set of lifting.
const cardioMinutesPerSet = 12;

/// From this many sets a session counts as long: an hour at an easy pace
/// (zone 2), half an hour at a moderate one.
const longCardioSets = 3.0;

/// Metres of climb that add one hard set on the quads of a hike or a
/// run: the way back down (lowering work) is what leaves them sore.
const climbMetresPerQuadSet = 400;

/// One cardio session as the load model sees it, done or planned: on
/// what, how long or how far, how hard, and how much it climbed.
class CardioDose {
  const CardioDose({
    required this.modality,
    required this.intensity,
    this.seconds,
    this.km,
    this.climbMeters = 0,
  });

  /// A planned session: what the week plan knows ahead of the day. Without
  /// [minutes] or [km] it counts as a session of the usual length
  /// ([usualMinutes]).
  factory CardioDose.planned({
    required CardioModality modality,
    required CardioIntensity intensity,
    int? minutes,
    double? km,
  }) => CardioDose(
    modality: modality,
    intensity: intensity,
    seconds: minutes == null ? null : minutes * 60,
    km: km,
  );

  final CardioModality modality;
  final CardioIntensity intensity;

  /// How long it took or will take; `null` when not known.
  final int? seconds;
  final double? km;

  /// Metres climbed (and, as a route comes back, gone down again).
  final num climbMeters;

  /// The minutes it counts for: its time; for a run, the time its distance
  /// takes at an easy pace when that is longer (a fast 15 km is still 15
  /// km of landings); without a time, the time of its distance, else
  /// [usualMinutes].
  double get minutes {
    final time = seconds == null ? null : seconds! / 60;
    final pace = easyMinutesPerKm(modality);
    final byDistance = km == null || pace == null ? null : km! * pace;
    if (time == null) return byDistance ?? usualMinutes(modality).toDouble();
    if (modality.isRunning && byDistance != null) {
      return math.max(time, byDistance);
    }
    return time;
  }
}

/// What a session takes out of the body: hard sets per muscle (what the
/// recovery model adds up) and the planners' 0-to-1 view of it.
class CardioLoad {
  const CardioLoad({
    required this.sets,
    required this.muscles,
    required this.intensity,
    required this.minutes,
  });

  static const none = CardioLoad(
    sets: 0,
    muscles: {},
    intensity: CardioIntensity.neutral,
    minutes: 0,
  );

  /// The session in hard sets, before it is shared out over the muscles.
  final double sets;

  /// Hard sets per muscle, each at most [maxCardioSetsOf] the modality.
  final Map<String, double> muscles;
  final CardioIntensity intensity;
  final double minutes;

  /// The legs, 0 to 1: the most loaded leg muscle against the most one
  /// session can lay on a muscle ([maxCardioSets]).
  double get legs => _share(_topOf(MuscleRegion.legs));

  /// The back and the shoulders, 0 to 1, as [legs].
  double get upper => _share(
    math.max(_topOf(MuscleRegion.back), _topOf(MuscleRegion.shoulders)),
  );

  /// The heart, the lungs and the energy, 0 to 1: the whole session
  /// against [maxCardioSets].
  double get systemic => _share(sets);

  bool get isHard => intensity.isHard;

  /// An hour easy, half an hour moderate or more ([longCardioSets]).
  bool get isLong => sets >= longCardioSets;

  /// Hard or long: after it, more today means easy only.
  bool get isTiring => isHard || isLong;

  double _topOf(MuscleRegion region) {
    var top = 0.0;
    for (final MapEntry(key: muscle, value: sets) in muscles.entries) {
      if (muscleRegionOf(muscle) == region && sets > top) top = sets;
    }
    return top;
  }

  static double _share(double sets) => math.min(1, sets / maxCardioSets);
}

/// The load of [dose]: its minutes ([CardioDose.minutes]) times its
/// intensity, one hard set for every [cardioMinutesPerSet] minutes at
/// zone 3, shared out over the modality's muscles
/// ([cardioMuscleProfile]). A climb adds to the quads of a hike or a run
/// ([climbMetresPerQuadSet]). No muscle takes more than
/// [maxCardioSetsOf] the modality from one session.
CardioLoad cardioLoadOf(CardioDose dose) {
  final minutes = dose.minutes;
  final sets = minutes * dose.intensity.weight / cardioMinutesPerSet;
  final cap = maxCardioSetsOf(dose.modality);
  final climbs =
      dose.modality == CardioModality.hike || dose.modality.isRunning;
  final muscles = <String, double>{
    for (final MapEntry(key: muscle, value: weight) in cardioMuscleProfile(
      dose.modality,
    ).entries)
      muscle: math.min(
        cap,
        sets * weight +
            (climbs && muscle == Muscle.quads
                ? dose.climbMeters / climbMetresPerQuadSet
                : 0),
      ),
  };
  return CardioLoad(
    sets: sets,
    muscles: muscles,
    intensity: dose.intensity,
    minutes: minutes,
  );
}

/// Minutes an easy kilometre takes, to tell a session's time by its
/// distance; `null` for what has no usual pace.
double? easyMinutesPerKm(CardioModality modality) => switch (modality) {
  CardioModality.outdoorRun || CardioModality.treadmill => 6,
  CardioModality.walk => 12,
  CardioModality.hike => 15,
  CardioModality.outdoorCycle || CardioModality.bike => 2.4,
  CardioModality.rowing || CardioModality.skiErg => 4.5,
  CardioModality.elliptical => 5,
  CardioModality.swim => 25,
  _ => null,
};

/// The length of a session when nothing says how long: what a session of
/// it usually lasts.
int usualMinutes(CardioModality modality) => switch (modality) {
  CardioModality.outdoorCycle => 60,
  CardioModality.hike => 90,
  CardioModality.other => 60,
  CardioModality.outdoorRun || CardioModality.swim => 45,
  _ => 30,
};
