import '../health/wellness_samples.dart';
import '../week_plan/calendar_day.dart';
import 'night_sleep.dart';
import 'wellness_rules.dart';

/// A span of time.
typedef TimeSpan = ({DateTime start, DateTime end});

/// Sleep samples of one source with no gap of [sleepSessionGap] or more
/// between them (docs/WELLNESS.md §1.2).
class SleepSession {
  const SleepSession({
    required this.source,
    required this.start,
    required this.end,
    required this.asleep,
    required this.hasStages,
    this.deep = Duration.zero,
    this.rem = Duration.zero,
    this.light = Duration.zero,
    this.stages = const [],
  });

  final String source;
  final DateTime start;
  final DateTime end;

  /// The spans asleep, in order, none touching another.
  final List<TimeSpan> asleep;

  /// Whether the source wrote light, deep or REM stages.
  final bool hasStages;
  final Duration deep;
  final Duration rem;
  final Duration light;

  /// The deep, REM and light spans in order of start.
  final List<({SleepStageKind kind, TimeSpan span})> stages;

  Duration get asleepTime => totalOf(asleep);

  /// The day this session's night belongs to.
  CalendarDay get day => nightOfSleepEnd(end);
}

/// The day a sleep that ended at [end] belongs to: its own, or the next
/// when it ended at or after [nightEndsAfterHour] (as `sleepByNight`).
CalendarDay nightOfSleepEnd(DateTime end) {
  final day = CalendarDay.of(end);
  return end.toLocal().hour >= nightEndsAfterHour ? day.addDays(1) : day;
}

const _asleepStages = {
  SleepStage.asleep,
  SleepStage.light,
  SleepStage.deep,
  SleepStage.rem,
};

/// The sessions in [samples], each of one source, in order of start.
List<SleepSession> sleepSessions(Iterable<SleepStageSample> samples) {
  final bySource = <String, List<SleepStageSample>>{};
  for (final sample in samples) {
    if (!sample.end.isAfter(sample.start)) continue;
    (bySource[sample.source] ??= []).add(sample);
  }
  final sessions = [
    for (final MapEntry(key: source, value: list) in bySource.entries)
      for (final cluster in _clusters(list)) _session(source, cluster),
  ]..sort((a, b) => a.start.compareTo(b.start));
  return sessions;
}

/// [samples] in groups less than [sleepSessionGap] apart.
List<List<SleepStageSample>> _clusters(List<SleepStageSample> samples) {
  samples.sort((a, b) => a.start.compareTo(b.start));
  final clusters = <List<SleepStageSample>>[];
  DateTime? clusterEnd;
  for (final sample in samples) {
    if (clusterEnd == null ||
        sample.start.difference(clusterEnd) >= sleepSessionGap) {
      clusters.add([sample]);
      clusterEnd = sample.end;
    } else {
      clusters.last.add(sample);
      if (sample.end.isAfter(clusterEnd)) clusterEnd = sample.end;
    }
  }
  return clusters;
}

SleepSession _session(String source, List<SleepStageSample> samples) {
  List<TimeSpan> spansOf(bool Function(SleepStage) stage) => unionOf([
    for (final sample in samples)
      if (stage(sample.stage)) (start: sample.start, end: sample.end),
  ]);
  var asleep = spansOf(_asleepStages.contains);
  // A Health Connect session without stages: the session is the sleep,
  // less any time its app marked awake.
  if (asleep.isEmpty) {
    asleep = subtract(
      spansOf((stage) => stage == SleepStage.session),
      spansOf((stage) => stage == SleepStage.awake),
    );
  }
  final deep = spansOf((stage) => stage == SleepStage.deep);
  final rem = spansOf((stage) => stage == SleepStage.rem);
  final light = spansOf((stage) => stage == SleepStage.light);
  return SleepSession(
    source: source,
    start: samples
        .map((sample) => sample.start)
        .reduce((a, b) => a.isBefore(b) ? a : b),
    end: samples
        .map((sample) => sample.end)
        .reduce((a, b) => a.isAfter(b) ? a : b),
    asleep: asleep,
    hasStages: deep.isNotEmpty || rem.isNotEmpty || light.isNotEmpty,
    deep: totalOf(deep),
    rem: totalOf(rem),
    light: totalOf(light),
    stages: [
      for (final span in deep) (kind: SleepStageKind.deep, span: span),
      for (final span in rem) (kind: SleepStageKind.rem, span: span),
      for (final span in light) (kind: SleepStageKind.light, span: span),
    ]..sort((a, b) => a.span.start.compareTo(b.span.start)),
  );
}

/// The night of one day: its main sleep, if there was one, and its naps,
/// all of one source.
class DayOfSleep {
  const DayOfSleep({this.main, this.naps = const []});

  final SleepSession? main;
  final List<SleepSession> naps;

  Duration get napTime =>
      naps.fold(Duration.zero, (sum, nap) => sum + nap.asleepTime);
}

/// The sleep of [day] among [sessions]: the night of one source, the one
/// with stages and the most time asleep when several recorded it. Its main
/// sleep is its longest session of [mainSleepMinimum] or more; its other
/// sessions of [napMinimum] or more are naps. Sources are never added
/// together.
DayOfSleep sleepOfDay(CalendarDay day, Iterable<SleepSession> sessions) {
  final bySource = <String, List<SleepSession>>{};
  for (final session in sessions) {
    if (session.day == day) (bySource[session.source] ??= []).add(session);
  }
  if (bySource.isEmpty) return const DayOfSleep();
  final mains = <String, SleepSession>{
    for (final MapEntry(key: source, value: list) in bySource.entries)
      if (_longest(list) case final longest?
          when longest.asleepTime >= mainSleepMinimum)
        source: longest,
  };
  final String source;
  if (mains.isNotEmpty) {
    source = mains.entries
        .reduce((a, b) => identical(_better(a.value, b.value), a.value) ? a : b)
        .key;
  } else {
    source = bySource.entries
        .reduce((a, b) => _asleepOf(a.value) >= _asleepOf(b.value) ? a : b)
        .key;
  }
  final main = mains[source];
  return DayOfSleep(
    main: main,
    naps: [
      for (final session in bySource[source]!)
        if (!identical(session, main) && session.asleepTime >= napMinimum)
          session,
    ],
  );
}

SleepSession? _longest(List<SleepSession> sessions) => sessions.isEmpty
    ? null
    : sessions.reduce((a, b) => b.asleepTime > a.asleepTime ? b : a);

/// The night to trust of two sources' nights: stages first, then the most
/// time asleep.
SleepSession _better(SleepSession a, SleepSession b) {
  if (a.hasStages != b.hasStages) return a.hasStages ? a : b;
  return b.asleepTime > a.asleepTime ? b : a;
}

Duration _asleepOf(List<SleepSession> sessions) =>
    sessions.fold(Duration.zero, (sum, session) => sum + session.asleepTime);

/// The night of [session] as the day keeps it.
NightSleep nightSleepOf(SleepSession session) {
  final asleep = session.asleep;
  final asleepMinutes = session.asleepTime.inMinutes;
  final inBed = session.end.difference(session.start).inMinutes;
  var awakenings = 0;
  for (var i = 1; i < asleep.length; i++) {
    if (asleep[i].start.difference(asleep[i - 1].end) >= awakeningMinimum) {
      awakenings++;
    }
  }
  int? stage(Duration time) => session.hasStages ? time.inMinutes : null;
  return NightSleep(
    start: session.start,
    end: session.end,
    asleepFrom: asleep.first.start,
    asleepTo: asleep.last.end,
    asleepMinutes: asleepMinutes,
    inBedMinutes: inBed,
    awakeMinutes: inBed - asleepMinutes,
    awakenings: awakenings,
    hasStages: session.hasStages,
    deepMinutes: stage(session.deep),
    remMinutes: stage(session.rem),
    lightMinutes: stage(session.light),
    source: session.source,
    stages: session.hasStages ? _segmentsOf(session) : const [],
  );
}

/// The stage spans of [session] in whole minutes after its start; a span
/// that rounds to nothing is left out.
List<SleepSegment> _segmentsOf(SleepSession session) => [
  for (final stage in session.stages)
    if (_minutesBetween(session.start, stage.span.start) case final from
        when _minutesBetween(session.start, stage.span.end) > from)
      SleepSegment(
        stage.kind,
        from,
        _minutesBetween(session.start, stage.span.end) - from,
      ),
];

/// Whole minutes from [from] to [to], rounded.
int _minutesBetween(DateTime from, DateTime to) =>
    (to.difference(from).inSeconds / 60).round();

/// [spans] merged where they overlap or touch, in order.
List<TimeSpan> unionOf(Iterable<TimeSpan> spans) {
  final ordered = [
    for (final span in spans)
      if (span.end.isAfter(span.start)) span,
  ]..sort((a, b) => a.start.compareTo(b.start));
  final merged = <TimeSpan>[];
  for (final span in ordered) {
    final last = merged.lastOrNull;
    if (last != null && !span.start.isAfter(last.end)) {
      if (span.end.isAfter(last.end)) {
        merged[merged.length - 1] = (start: last.start, end: span.end);
      }
    } else {
      merged.add(span);
    }
  }
  return merged;
}

/// [spans] without the time [cut] covers; both merged and in order.
List<TimeSpan> subtract(List<TimeSpan> spans, List<TimeSpan> cut) {
  final result = <TimeSpan>[];
  for (final span in spans) {
    var start = span.start;
    for (final piece in cut) {
      if (!piece.end.isAfter(start) || !piece.start.isBefore(span.end)) {
        continue;
      }
      if (piece.start.isAfter(start)) {
        result.add((start: start, end: piece.start));
      }
      if (piece.end.isAfter(start)) start = piece.end;
    }
    if (span.end.isAfter(start)) result.add((start: start, end: span.end));
  }
  return result;
}

Duration totalOf(Iterable<TimeSpan> spans) => spans.fold(
  Duration.zero,
  (sum, span) => sum + span.end.difference(span.start),
);
