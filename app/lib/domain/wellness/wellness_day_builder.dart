import '../health/health_store.dart';
import '../week_plan/calendar_day.dart';
import 'sleep_sessions.dart';
import 'wellness_day.dart';
import 'wellness_rules.dart';

/// What the health store gave for a stretch of days, enough to build each
/// of them: the sleep sessions from the night before the first day on, and
/// the samples of the same time.
class WellnessRead {
  const WellnessRead({
    this.sessions = const [],
    this.heartRates = const [],
    this.restingRates = const [],
    this.hrv = const [],
    this.respiratoryRates = const [],
    this.bloodOxygen = const [],
    this.temperatures = const [],
    this.vo2Max = const [],
    this.workouts = const [],
    this.steps = const {},
    this.activeEnergy = const {},
  });

  final List<SleepSession> sessions;
  final List<HeartRateSample> heartRates;
  final List<RestingHeartRate> restingRates;
  final List<HrvSample> hrv;
  final List<HealthReading> respiratoryRates;
  final List<HealthReading> bloodOxygen;
  final List<TemperatureSample> temperatures;
  final List<HealthReading> vo2Max;

  /// The time of recorded workouts, left out of the day heart rate.
  final List<TimeSpan> workouts;

  /// The store's totals of each day.
  final Map<CalendarDay, double> steps;
  final Map<CalendarDay, double> activeEnergy;
}

/// The values of [day] from [read] (docs/WELLNESS.md §1.3): the night that
/// ended on it and the day's signals, implausible values dropped.
WellnessDay wellnessDayOf(CalendarDay day, WellnessRead read) {
  final night = sleepOfDay(day, read.sessions);
  final main = night.main;
  final sleep = main == null ? null : nightSleepOf(main);
  final window = sleep == null
      ? null
      : (start: sleep.asleepFrom, end: sleep.asleepTo);
  final napMinutes = night.napTime.inMinutes;
  final (hrv, hrvKind) = _hrv(read.hrv, window);
  final (nightHr, restingKind) = _nightHeartRate(day, read, window);
  final (temperature, temperatureKind) = _temperature(
    read.temperatures,
    window,
  );
  return WellnessDay(
    day: day,
    sleep: sleep,
    naps: napMinutes > 0 ? napMinutes : null,
    hrv: hrv,
    hrvKind: hrvKind,
    nightHr: nightHr,
    restingKind: restingKind,
    dayHr: _dayHeartRate(day, read, window),
    respiratoryRate: _meanInWindow(
      read.respiratoryRates,
      window,
      plausibleRespiratoryRate,
    ),
    spo2: _meanInWindow(read.bloodOxygen, window, plausibleSpo2),
    temperature: temperature,
    temperatureKind: temperatureKind,
    steps: read.steps[day]?.round(),
    activeEnergy: read.activeEnergy[day],
    vo2max: _latestOn(day, read.vo2Max),
  );
}

bool _inside(DateTime start, DateTime end, TimeSpan window) =>
    !end.isBefore(window.start) && !start.isAfter(window.end);

double? _mean(Iterable<double> values) {
  var sum = 0.0;
  var count = 0;
  for (final value in values) {
    sum += value;
    count++;
  }
  return count == 0 ? null : sum / count;
}

/// The mean HRV in the night window, of one kind only (the one most of
/// the samples are).
(double?, HrvKind?) _hrv(List<HrvSample> samples, TimeSpan? window) {
  if (window == null) return (null, null);
  final byKind = <HrvKind, List<double>>{};
  for (final sample in samples) {
    if (_inside(sample.at, sample.at, window) &&
        plausibleHrv.contains(sample.milliseconds)) {
      (byKind[sample.kind] ??= []).add(sample.milliseconds);
    }
  }
  if (byKind.isEmpty) return (null, null);
  final kind = byKind.entries
      .reduce((a, b) => b.value.length > a.value.length ? b : a)
      .key;
  return (_mean(byKind[kind]!), kind);
}

/// The mean heart rate in the night window with enough samples, else the
/// store's resting heart rate of [day].
(double?, RestingKind?) _nightHeartRate(
  CalendarDay day,
  WellnessRead read,
  TimeSpan? window,
) {
  if (window != null) {
    final inWindow = [
      for (final sample in read.heartRates)
        if (_inside(sample.at, sample.at, window) &&
            plausibleNightHeartRate.contains(sample.beatsPerMinute))
          sample.beatsPerMinute,
    ];
    if (inWindow.length >= nightHeartRateMinimumSamples) {
      return (_mean(inWindow), RestingKind.night);
    }
  }
  final resting = _mean([
    for (final rate in read.restingRates)
      if (CalendarDay.of(rate.at) == day &&
          plausibleNightHeartRate.contains(rate.beatsPerMinute))
        rate.beatsPerMinute,
  ]);
  return resting == null ? (null, null) : (resting, RestingKind.store);
}

/// The mean heart rate of the waking day before [day]'s night: from the
/// end of the previous main sleep (or [assumedWakingDay] before this
/// night) to the start of this one, workouts left out.
double? _dayHeartRate(CalendarDay day, WellnessRead read, TimeSpan? window) {
  if (window == null) return null;
  final before = sleepOfDay(day.addDays(-1), read.sessions).main;
  final from =
      before?.asleep.last.end ?? window.start.subtract(assumedWakingDay);
  final awake = (start: from, end: window.start);
  if (!awake.end.isAfter(awake.start)) return null;
  final rates = [
    for (final sample in read.heartRates)
      if (sample.at.isAfter(awake.start) &&
          sample.at.isBefore(awake.end) &&
          plausibleDayHeartRate.contains(sample.beatsPerMinute) &&
          !read.workouts.any((w) => _inside(sample.at, sample.at, w)))
        sample.beatsPerMinute,
  ];
  return rates.length >= dayHeartRateMinimumSamples ? _mean(rates) : null;
}

double? _meanInWindow(
  List<HealthReading> readings,
  TimeSpan? window,
  PlausibleRange range,
) {
  if (window == null) return null;
  return _mean([
    for (final reading in readings)
      if (_inside(reading.start, reading.end, window) &&
          range.contains(reading.value))
        reading.value,
  ]);
}

/// The mean temperature in the night window, of one kind.
(double?, TemperatureKind?) _temperature(
  List<TemperatureSample> samples,
  TimeSpan? window,
) {
  if (window == null) return (null, null);
  for (final kind in TemperatureKind.values) {
    final range = kind == TemperatureKind.celsius
        ? plausibleTemperature
        : plausibleTemperatureDeviation;
    final mean = _mean([
      for (final sample in samples)
        if (sample.kind == kind &&
            _inside(sample.start, sample.end, window) &&
            range.contains(sample.celsius))
          sample.celsius,
    ]);
    if (mean != null) return (mean, kind);
  }
  return (null, null);
}

/// The last reading taken on [day].
double? _latestOn(CalendarDay day, List<HealthReading> readings) {
  HealthReading? latest;
  for (final reading in readings) {
    if (CalendarDay.of(reading.start) != day) continue;
    if (latest == null || reading.start.isAfter(latest.start)) latest = reading;
  }
  return latest?.value;
}
