import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/model/workout.dart';

/// A health store in memory: remembers what was written, gives back what a
/// test put in.
class FakeHealthStore implements HealthStore {
  FakeHealthStore({
    this.state = HealthAvailability.available,
    this.grant = true,
  });

  HealthAvailability state;
  bool grant;

  @override
  String origin = importedFromAppleHealth;
  int accessAsks = 0;

  /// Of [accessAsks], those that took the sleep and heart data with them.
  int accessAsksWithWellness = 0;
  int bodyAccessAsks = 0;

  /// Of [accessAsks], those that asked for reads only (Wellness focus).
  int readOnlyAccessAsks = 0;

  /// The writes asked for after a read-only connection.
  int writeAccessAsks = 0;
  int wellnessAccessAsks = 0;

  final workouts = <HealthWorkout>[];
  final writtenWeights = <(DateTime, double)>[];
  final writtenBodyFat = <(DateTime, double)>[];

  /// Weight, body fat and lean mass in the store.
  final body = <HealthBodySample>[];
  int bodyReads = 0;

  /// Where each read of the body started.
  final bodyReadFroms = <DateTime>[];

  /// The store reports an error on reading the body.
  bool failBodyRead = false;
  final storedWorkouts = <HealthWorkoutSample>[];
  final restingRates = <RestingHeartRate>[];
  final heartRateSamples = <HeartRateSample>[];
  int heartRateReads = 0;
  final sleepSpans = <SleepSpan>[];

  // What Wellness reads.
  final sleepSamples = <SleepStageSample>[];
  final hrvSamples = <HrvSample>[];
  final breathing = <HealthReading>[];
  final oxygen = <HealthReading>[];
  final temperatures = <TemperatureSample>[];
  final vo2 = <HealthReading>[];

  /// Steps and active energy at a moment each, totalled per span asked.
  final activity = <(ActivityTotal, DateTime, double)>[];

  /// Where each read of sleep stages started and ended.
  final sleepReads = <(DateTime, DateTime)>[];

  /// Whether a read fails, by the read's name ('sleepStages', 'heartRates',
  /// 'restingHeartRates', 'recordedWorkouts', 'heartRateVariability',
  /// 'respiratoryRates', 'bloodOxygen', 'sleepTemperatures', 'vo2Max',
  /// 'activityTotal') and where it starts and ends.
  bool Function(String read, DateTime from, DateTime to)? fails;

  bool _fails(String read, DateTime from, DateTime to) =>
      fails?.call(read, from, to) ?? false;

  @override
  Future<HealthAvailability> availability() async => state;

  @override
  Future<bool> requestAccess({
    required bool wellness,
    bool writes = true,
  }) async {
    accessAsks++;
    if (wellness) accessAsksWithWellness++;
    if (!writes) readOnlyAccessAsks++;
    return grant;
  }

  @override
  Future<bool> requestWriteAccess() async {
    writeAccessAsks++;
    return grant;
  }

  @override
  Future<bool> requestWellnessAccess() async {
    wellnessAccessAsks++;
    return grant;
  }

  @override
  Future<bool> requestBodyAccess() async {
    bodyAccessAsks++;
    return grant;
  }

  @override
  Future<bool> writeWorkout(HealthWorkout workout) async {
    workouts.add(workout);
    return true;
  }

  @override
  Future<bool> writeBodyWeight(DateTime at, double kilograms) async {
    writtenWeights.add((at, kilograms));
    return true;
  }

  @override
  Future<bool> writeBodyFat(DateTime at, double percent) async {
    writtenBodyFat.add((at, percent));
    return true;
  }

  @override
  Future<List<HealthBodySample>?> bodySamples(
    DateTime from,
    DateTime to,
  ) async {
    bodyReads++;
    bodyReadFroms.add(from);
    if (failBodyRead) return null;
    return [
      for (final sample in body)
        if (!sample.at.isBefore(from) && !sample.at.isAfter(to)) sample,
    ];
  }

  @override
  Future<List<HealthWorkoutSample>?> recordedWorkouts(
    DateTime from,
    DateTime to,
  ) async {
    if (_fails('recordedWorkouts', from, to)) return null;
    return [
      for (final workout in storedWorkouts)
        if (!workout.start.isBefore(from) && !workout.start.isAfter(to))
          workout,
    ];
  }

  @override
  Future<List<RestingHeartRate>?> restingHeartRates(
    DateTime from,
    DateTime to,
  ) async => _fails('restingHeartRates', from, to) ? null : restingRates;

  @override
  Future<List<HeartRateSample>?> heartRates(DateTime from, DateTime to) async {
    heartRateReads++;
    if (_fails('heartRates', from, to)) return null;
    return [
      for (final sample in heartRateSamples)
        if (!sample.at.isBefore(from) && !sample.at.isAfter(to)) sample,
    ];
  }

  @override
  Future<List<SleepSpan>> sleep(DateTime from, DateTime to) async => sleepSpans;

  @override
  Future<List<SleepStageSample>?> sleepStages(
    DateTime from,
    DateTime to,
  ) async {
    sleepReads.add((from, to));
    if (_fails('sleepStages', from, to)) return null;
    return [
      for (final sample in sleepSamples)
        if (sample.end.isAfter(from) && sample.start.isBefore(to)) sample,
    ];
  }

  @override
  Future<List<HrvSample>?> heartRateVariability(
    DateTime from,
    DateTime to,
  ) async {
    if (_fails('heartRateVariability', from, to)) return null;
    return [
      for (final sample in hrvSamples)
        if (!sample.at.isBefore(from) && !sample.at.isAfter(to)) sample,
    ];
  }

  @override
  Future<List<HealthReading>?> respiratoryRates(DateTime from, DateTime to) =>
      _within('respiratoryRates', breathing, from, to);

  @override
  Future<List<HealthReading>?> bloodOxygen(DateTime from, DateTime to) =>
      _within('bloodOxygen', oxygen, from, to);

  @override
  Future<List<TemperatureSample>?> sleepTemperatures(
    DateTime from,
    DateTime to,
  ) async {
    if (_fails('sleepTemperatures', from, to)) return null;
    return [
      for (final sample in temperatures)
        if (!sample.end.isBefore(from) && !sample.start.isAfter(to)) sample,
    ];
  }

  @override
  Future<List<HealthReading>?> vo2Max(DateTime from, DateTime to) =>
      _within('vo2Max', vo2, from, to);

  @override
  Future<({double? total})?> activityTotal(
    ActivityTotal kind,
    DateTime from,
    DateTime to,
  ) async {
    if (_fails('activityTotal', from, to)) return null;
    double? total;
    for (final (what, at, value) in activity) {
      if (what == kind && !at.isBefore(from) && at.isBefore(to)) {
        total = (total ?? 0) + value;
      }
    }
    return (total: total);
  }

  Future<List<HealthReading>?> _within(
    String read,
    List<HealthReading> readings,
    DateTime from,
    DateTime to,
  ) async {
    if (_fails(read, from, to)) return null;
    return [
      for (final reading in readings)
        if (!reading.end.isBefore(from) && !reading.start.isAfter(to)) reading,
    ];
  }
}
