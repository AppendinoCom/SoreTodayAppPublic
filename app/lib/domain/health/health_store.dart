import '../heart_rate/workout_heart_rate.dart';
import '../week_plan/calendar_day.dart';
import 'health_body.dart';
import 'wellness_samples.dart';

export '../heart_rate/workout_heart_rate.dart' show HeartRateSample;
export 'health_body.dart' show HealthBodyMetric, HealthBodySample;
export 'wellness_samples.dart';

/// The kind of workout as the phone's health store files it.
enum HealthWorkoutType {
  strength,
  running,
  cycling,
  rowing,
  walking,
  swimming,
  elliptical,
  stairs,
  hiit,
  hiking,

  /// Sports another activity is filed as when its name says which.
  soccer,
  tennis,
  yoga,
  skiing,

  /// A sport of no kind above.
  other,

  /// Cardio of no kind above, or several kinds.
  mixedCardio,
}

/// Whether the phone's health store can be used here.
enum HealthAvailability {
  /// Ready: permissions can be asked for.
  available,

  /// The store exists but needs an install or update first (Health
  /// Connect on older Android).
  needsInstall,

  /// No health store on this device (an iPad, a work profile, a platform
  /// without one).
  unavailable,
}

/// A finished workout to write.
class HealthWorkout {
  const HealthWorkout({
    required this.id,
    required this.type,
    required this.start,
    required this.end,
    this.title,
    this.kilocalories,
    this.meters,
    this.route = const [],
  });

  /// The app's id, so a workout is never written twice.
  final String id;
  final HealthWorkoutType type;
  final DateTime start;
  final DateTime end;
  final String? title;

  /// Energy burned when the app knows it; `null` otherwise.
  final int? kilocalories;

  /// Distance covered, for cardio.
  final int? meters;

  /// The GPS route of an outing recorded with GPS, in time order; empty
  /// for the rest.
  final List<HealthRoutePoint> route;
}

/// The ids this app goes by in a health store: its Android package, which
/// is also the bundle id of an iPhone build from Xcode, and the bundle id
/// of the App Store and TestFlight build. A phone may have both.
const _ownSources = ['com.techcloud.soretoday', 'com.soretoday.app'];

/// Whether this app, its watch app or its other build wrote a sample of
/// [sourceId].
bool isOwnHealthSource(String sourceId) =>
    _ownSources.any((own) => sourceId == own || sourceId.startsWith('$own.'));

/// A workout in the phone's health store, as another app or device
/// recorded it (Apple's Workout app, a Garmin, Strava).
class HealthWorkoutSample {
  const HealthWorkoutSample({
    required this.sampleId,
    required this.type,
    required this.start,
    required this.end,
    required this.fromThisApp,
    this.meters,
    this.indoor = false,
    this.climbMeters,
  });

  /// The store's own id of the workout.
  final String sampleId;
  final HealthWorkoutType type;
  final DateTime start;
  final DateTime end;

  /// Distance covered, where the store has it.
  final int? meters;

  /// Written by this app or its watch app; never imported back.
  final bool fromThisApp;

  /// Done indoors, as the store says (a treadmill run, a ride on a
  /// stationary bike); `false` when it does not say.
  final bool indoor;

  /// Metres climbed, where the store has them.
  final int? climbMeters;

  int get seconds => end.difference(start).inSeconds;
}

/// One point of a route as the health store takes it.
class HealthRoutePoint {
  const HealthRoutePoint({
    required this.latitude,
    required this.longitude,
    required this.time,
    this.altitude,
  });

  final double latitude;
  final double longitude;
  final DateTime time;
  final double? altitude;
}

/// A span the lifter slept.
class SleepSpan {
  const SleepSpan(this.start, this.end);

  final DateTime start;
  final DateTime end;
}

/// A resting heart rate sample, in beats per minute.
class RestingHeartRate {
  const RestingHeartRate(this.at, this.beatsPerMinute);

  final DateTime at;
  final double beatsPerMinute;
}

/// The phone's health store (Apple Health, Health Connect) as this app
/// uses it. Every call is safe where the store is missing or access is
/// denied: writes report `false`, reads return nothing.
abstract interface class HealthStore {
  /// What a workout brought in from this store is marked with
  /// (`Workout.importedFrom`): Apple Health or Health Connect.
  String get origin;

  Future<HealthAvailability> availability();

  /// Asks the lifter for access to what this app reads and writes, with
  /// the sleep and heart data of Wellness only when [wellness] is set
  /// (docs/WELLNESS.md §1.6); `true` when the request went through (the
  /// store may still hide what was refused: Apple Health never says which
  /// reads were denied). With [wellness] on Android also asks to read
  /// history older than 30 days. Without [writes] only reads are asked
  /// for, as in Wellness focus (docs/APP_FOCUS.md decision 7); the writes
  /// follow with [requestWriteAccess] the first time one is needed.
  Future<bool> requestAccess({required bool wellness, bool writes = true});

  /// Asks to write workouts (with their routes), body weight and body fat,
  /// after a connection that asked for reads only. `true` when the request
  /// went through.
  Future<bool> requestWriteAccess();

  /// Asks only for the sleep and heart data of Wellness (§1.1), for a
  /// lifter who turned the integration on before Wellness read them; on
  /// Android with the history older than 30 days. `true` when the request
  /// went through.
  Future<bool> requestWellnessAccess();

  /// Asks only to read the body: weight, body fat and lean mass. `true`
  /// when the request went through; Apple Health never says whether the
  /// lifter allowed it, so nothing coming back is the only sign.
  Future<bool> requestBodyAccess();

  Future<bool> writeWorkout(HealthWorkout workout);

  Future<bool> writeBodyWeight(DateTime at, double kilograms);

  /// [percent] from 0 to 100.
  Future<bool> writeBodyFat(DateTime at, double percent);

  /// Weight, body fat and lean mass samples between [from] and [to], by
  /// any app or device; empty without access, `null` when the read failed
  /// (the store reported an error, the phone was locked).
  Future<List<HealthBodySample>?> bodySamples(DateTime from, DateTime to);

  /// Asleep spans between [from] and [to]; empty also when the read failed.
  Future<List<SleepSpan>> sleep(DateTime from, DateTime to);

  // The reads below give `null` when the read failed (the store reported
  // an error, the phone was locked, a quota ran out) and an empty list when
  // the store has nothing readable: no data, or no access.

  /// Workouts recorded between [from] and [to], by any app or device.
  Future<List<HealthWorkoutSample>?> recordedWorkouts(
    DateTime from,
    DateTime to,
  );

  Future<List<RestingHeartRate>?> restingHeartRates(DateTime from, DateTime to);

  /// Heart-rate readings between [from] and [to], from any app or device;
  /// empty without access (the lifter may not have granted it).
  Future<List<HeartRateSample>?> heartRates(DateTime from, DateTime to);

  /// Sleep samples between [from] and [to] with their stage and source.
  Future<List<SleepStageSample>?> sleepStages(DateTime from, DateTime to);

  /// Heart rate variability readings, SDNN on iOS and RMSSD on Android.
  Future<List<HrvSample>?> heartRateVariability(DateTime from, DateTime to);

  /// Breaths per minute.
  Future<List<HealthReading>?> respiratoryRates(DateTime from, DateTime to);

  /// Blood oxygen saturation, in percent (0–100).
  Future<List<HealthReading>?> bloodOxygen(DateTime from, DateTime to);

  /// Temperature during sleep: the wrist's on iOS, the skin's deviation on
  /// Android.
  Future<List<TemperatureSample>?> sleepTemperatures(
    DateTime from,
    DateTime to,
  );

  /// VO₂ max readings, in ml/kg/min.
  Future<List<HealthReading>?> vo2Max(DateTime from, DateTime to);

  /// The [kind] total between [from] and [to], apps that overlap counted
  /// once; a `null` total without data or access, `null` when the read
  /// failed.
  Future<({double? total})?> activityTotal(
    ActivityTotal kind,
    DateTime from,
    DateTime to,
  );
}

/// What the recovery model may use one day: resting heart rate and sleep
/// per day, read from the health store. Empty when the integration is off
/// or nothing is there.
class ReadinessInputs {
  const ReadinessInputs({
    this.restingHeartRate = const {},
    this.sleep = const {},
  });

  /// The mean resting heart rate of each day, in beats per minute.
  final Map<CalendarDay, double> restingHeartRate;

  /// The sleep of the night that ended on each day.
  final Map<CalendarDay, Duration> sleep;

  bool get isEmpty => restingHeartRate.isEmpty && sleep.isEmpty;
}
