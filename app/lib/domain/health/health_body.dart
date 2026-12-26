import '../body/measurement.dart';
import '../body_weight/body_weight.dart';
import '../week_plan/calendar_day.dart';

/// What the app reads of the lifter's body from the phone's health store.
enum HealthBodyMetric {
  /// Body mass, in kilograms.
  weight,

  /// Body fat, in percent (0–100).
  bodyFat,

  /// Lean body mass, in kilograms.
  leanMass,
}

/// One body sample in the health store (a scale's reading, a typed entry
/// in the Health app).
class HealthBodySample {
  const HealthBodySample({
    required this.sampleId,
    required this.metric,
    required this.at,
    required this.value,
    this.fromThisApp = false,
    this.source,
  });

  /// The store's own id of the sample: stable, so it is kept once.
  final String sampleId;
  final HealthBodyMetric metric;

  /// When it was measured, as the store says.
  final DateTime at;

  /// Kilograms for weight and lean mass, percent for body fat.
  final double value;

  /// Written by this app (a weigh-in typed here); never read back.
  final bool fromThisApp;

  /// The app or device that recorded it, as the store names it.
  final String? source;

  CalendarDay get day => CalendarDay.of(at);
}

/// Body fat as a percentage: Apple Health gives a fraction (0.184), Health
/// Connect a percentage (18.4). No one has 1 % body fat or less, so a value
/// up to 1 is a fraction.
double bodyFatPercentOf(double raw) => raw <= 1 ? raw * 100 : raw;

/// Whether [value] is a sensible reading of [metric]; others are left out.
bool isPlausible(HealthBodyMetric metric, double value) =>
    value.isFinite &&
    switch (metric) {
      HealthBodyMetric.weight ||
      HealthBodyMetric.leanMass => value >= 1 && value <= 1000,
      HealthBodyMetric.bodyFat => value > 1 && value < 100,
    };

/// How far back the first import reads: all of the store's history.
final firstBodyImport = DateTime.utc(2000);

/// How far before the last import a later import reads again: samples a
/// scale syncs late come in, and samples deleted in the store meanwhile go.
const bodyImportOverlap = Duration(days: 60);

/// Where an import starts: everything the first time, else a while before
/// the last import.
DateTime bodyImportFrom(DateTime? lastImport) => lastImport == null
    ? firstBodyImport
    : lastImport.subtract(bodyImportOverlap);

/// What one import changes in the device's copy of the store.
class BodyImportPlan {
  const BodyImportPlan({required this.keep, required this.remove});

  /// Samples to save, new or changed.
  final List<HealthBodySample> keep;

  /// Ids of saved samples the store no longer has.
  final Set<String> remove;

  bool get isEmpty => keep.isEmpty && remove.isEmpty;
}

/// The import of [fetched], everything the store has from the import's
/// start on. Samples of this app and implausible values stay out; a saved
/// sample of that span ([storedInSpan]) missing from [fetched] was deleted
/// in the store and goes.
BodyImportPlan planBodyImport(
  Iterable<HealthBodySample> fetched, {
  required Set<String> storedInSpan,
}) {
  final keep = [
    for (final sample in fetched)
      if (!sample.fromThisApp && isPlausible(sample.metric, sample.value))
        sample,
  ];
  final present = {for (final sample in keep) sample.sampleId};
  return BodyImportPlan(keep: keep, remove: storedInSpan.difference(present));
}

/// The reading of [metric] each day: the first of the day, the way a
/// morning weigh-in before breakfast is the one to compare. Later readings
/// of the same day (after a meal, a second step on the scale) are passed
/// over, and so are readings no neighbour supports ([outlierIds]), so a
/// child on the scale or a value in the wrong unit never counts.
Map<CalendarDay, HealthBodySample> firstOfEachDay(
  Iterable<HealthBodySample> samples,
  HealthBodyMetric metric,
) {
  final all = samples.toList();
  final out = outlierIds(all, metric);
  final days = <CalendarDay, HealthBodySample>{};
  for (final sample in all) {
    if (sample.metric != metric || out.contains(sample.sampleId)) continue;
    final known = days[sample.day];
    if (known == null ||
        sample.at.isBefore(known.at) ||
        (sample.at == known.at &&
            sample.sampleId.compareTo(known.sampleId) < 0)) {
      days[sample.day] = sample;
    }
  }
  return days;
}

/// The id a day's weight from the store goes by.
String healthWeighInId(String sampleId) => 'health:$sampleId';

/// The lifter's weight day by day, oldest first: what they typed, and the
/// store's reading ([firstOfEachDay]) on days they typed nothing. A typed
/// weigh-in always wins its day.
List<WeighIn> mergedWeighIns(
  Iterable<WeighIn> typed,
  Iterable<HealthBodySample> samples,
) {
  final byDay = {for (final weighIn in typed) weighIn.day: weighIn};
  for (final MapEntry(key: day, value: sample) in firstOfEachDay(
    samples,
    HealthBodyMetric.weight,
  ).entries) {
    byDay.putIfAbsent(
      day,
      () => WeighIn(
        id: healthWeighInId(sample.sampleId),
        day: day,
        kilograms: _round(sample.value, 100),
        source: WeighInSource.health,
      ),
    );
  }
  return sortedByDay(byDay.values);
}

/// A value of the lifter's body on a day, and where it came from.
class BodyValue {
  const BodyValue(this.day, this.value, {required this.fromHealth});

  final CalendarDay day;
  final double value;
  final bool fromHealth;
}

/// Body fat day by day, oldest first: the lifter's own measurements, and
/// the store's on days without one.
List<BodyValue> mergedBodyFat(
  Iterable<Measurement> measurements,
  Iterable<HealthBodySample> samples,
) {
  final byDay = <CalendarDay, BodyValue>{
    for (final m in measurements)
      if (m.kind == MeasurementKind.bodyFat)
        m.day: BodyValue(m.day, m.value, fromHealth: false),
  };
  for (final MapEntry(key: day, value: sample) in firstOfEachDay(
    samples,
    HealthBodyMetric.bodyFat,
  ).entries) {
    byDay.putIfAbsent(
      day,
      () => BodyValue(day, _round(sample.value, 10), fromHealth: true),
    );
  }
  return _byDay(byDay.values);
}

/// Lean body mass day by day, oldest first, in kilograms; only from the
/// store, nothing typed has it.
List<BodyValue> leanMassByDay(Iterable<HealthBodySample> samples) => _byDay([
  for (final MapEntry(key: day, value: sample) in firstOfEachDay(
    samples,
    HealthBodyMetric.leanMass,
  ).entries)
    BodyValue(day, _round(sample.value, 100), fromHealth: true),
]);

/// Fat mass in kilograms, only on days that have both a weight and a body
/// fat; never estimated across days.
List<BodyValue> fatMassByDay(
  Iterable<WeighIn> weighIns,
  Iterable<BodyValue> bodyFat,
) {
  final weights = {for (final w in weighIns) w.day: w};
  return _byDay([
    for (final fat in bodyFat)
      if (weights[fat.day] case final weighIn?)
        BodyValue(
          fat.day,
          _round(weighIn.kilograms * fat.value / 100, 100),
          fromHealth: fat.fromHealth && weighIn.isFromHealth,
        ),
  ]);
}

List<BodyValue> _byDay(Iterable<BodyValue> values) =>
    [...values]..sort((a, b) => a.day.compareTo(b.day));

double _round(double value, int per) => (value * per).round() / per;

/// How many readings on each side of one judge it.
const _neighboursEachSide = 3;

/// Readings further apart than this do not judge each other: a body can
/// change a lot over months.
const _neighbourReach = Duration(days: 60);

/// Fewer neighbours than this and a reading is kept: nothing to judge by.
const _minNeighbours = 3;

/// How far a reading may lie from the middle of its neighbours and still
/// be the lifter's: day-to-day water and a scale's noise stay inside, a
/// value in the wrong unit (82.5 lb read as 37.4 kg) or another person on
/// the scale does not.
double outlierTolerance(HealthBodyMetric metric, double middle) =>
    switch (metric) {
      HealthBodyMetric.weight || HealthBodyMetric.leanMass =>
        middle.abs() * 0.08 < 3 ? 3 : middle.abs() * 0.08,
      HealthBodyMetric.bodyFat => 6,
    };

/// The ids of [samples] of [metric] that no neighbouring reading supports:
/// a reading further than [outlierTolerance] from the median of the up to
/// three readings before and three after it, within 60 days. A reading
/// with fewer than three such neighbours is kept. Two odd readings in a row
/// among many usual ones are both left out, since the median is the usual
/// value.
Set<String> outlierIds(
  Iterable<HealthBodySample> samples,
  HealthBodyMetric metric,
) {
  final series = [
    for (final sample in samples)
      if (sample.metric == metric) sample,
  ]..sort((a, b) => a.at.compareTo(b.at));
  final outliers = <String>{};
  for (final (index, sample) in series.indexed) {
    final around = _neighbours(series, index);
    if (around.length < _minNeighbours) continue;
    final middle = _median(around);
    if ((sample.value - middle).abs() > outlierTolerance(metric, middle)) {
      outliers.add(sample.sampleId);
    }
  }
  return outliers;
}

/// [samples] without the outliers of each metric ([outlierIds]).
List<HealthBodySample> withoutOutliers(Iterable<HealthBodySample> samples) {
  final all = samples.toList();
  final out = {
    for (final metric in HealthBodyMetric.values) ...outlierIds(all, metric),
  };
  return [
    for (final sample in all)
      if (!out.contains(sample.sampleId)) sample,
  ];
}

List<double> _neighbours(List<HealthBodySample> series, int index) {
  final at = series[index].at;
  bool near(HealthBodySample other) =>
      other.at.difference(at).abs() <= _neighbourReach;
  return [
    for (var i = index - 1; i >= 0 && i >= index - _neighboursEachSide; i--)
      if (near(series[i])) series[i].value,
    for (
      var i = index + 1;
      i < series.length && i <= index + _neighboursEachSide;
      i++
    )
      if (near(series[i])) series[i].value,
  ];
}

double _median(List<double> values) {
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid]
      : (sorted[mid - 1] + sorted[mid]) / 2;
}
