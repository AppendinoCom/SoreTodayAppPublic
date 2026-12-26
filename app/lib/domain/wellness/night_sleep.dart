import 'wellness_json.dart';

/// A stage of sleep the source wrote.
enum SleepStageKind { deep, rem, light }

/// One stretch of a stage, in whole minutes after the night's start:
/// what the Sleep page draws as stages over the night.
class SleepSegment {
  const SleepSegment(this.kind, this.fromMinute, this.minutes);

  final SleepStageKind kind;
  final int fromMinute;
  final int minutes;

  List<Object> toJson() => [kind.name, fromMinute, minutes];

  static SleepSegment? fromJson(Object? json) {
    if (json is! List<Object?> || json.length != 3) return null;
    final kind = jsonEnum(SleepStageKind.values, json[0]);
    final from = jsonInt(json[1]);
    final minutes = jsonInt(json[2]);
    if (kind == null || from == null || minutes == null) return null;
    return SleepSegment(kind, from, minutes);
  }

  @override
  bool operator ==(Object other) =>
      other is SleepSegment &&
      other.kind == kind &&
      other.fromMinute == fromMinute &&
      other.minutes == minutes;

  @override
  int get hashCode => Object.hash(kind, fromMinute, minutes);
}

/// The main sleep of a night (docs/WELLNESS.md §1.2). Times are moments;
/// durations are whole minutes.
class NightSleep {
  const NightSleep({
    required this.start,
    required this.end,
    required this.asleepFrom,
    required this.asleepTo,
    required this.asleepMinutes,
    required this.inBedMinutes,
    required this.awakeMinutes,
    required this.awakenings,
    required this.hasStages,
    this.deepMinutes,
    this.remMinutes,
    this.lightMinutes,
    this.source,
    this.stages = const [],
  });

  /// The first and last moment of the session, awake and in-bed time at
  /// its ends included.
  final DateTime start;
  final DateTime end;

  /// The night window: the first moment asleep to the last.
  final DateTime asleepFrom;
  final DateTime asleepTo;

  final int asleepMinutes;

  /// [start] to [end], awake time included.
  final int inBedMinutes;

  /// In bed and not asleep.
  final int awakeMinutes;

  /// Awake spans of five minutes or more inside the night window.
  final int awakenings;

  /// `false` when the source wrote only "asleep": then deep, REM and light
  /// are not known (`null`).
  final bool hasStages;
  final int? deepMinutes;
  final int? remMinutes;
  final int? lightMinutes;

  /// The app or device that recorded the night.
  final String? source;

  /// The stages in order, empty without stages (and for nights stored
  /// before they were kept). Time between them is awake.
  final List<SleepSegment> stages;

  Map<String, Object?> toJson() => {
    'start': start.toUtc().toIso8601String(),
    'end': end.toUtc().toIso8601String(),
    'asleepFrom': asleepFrom.toUtc().toIso8601String(),
    'asleepTo': asleepTo.toUtc().toIso8601String(),
    'asleepMinutes': asleepMinutes,
    'inBedMinutes': inBedMinutes,
    'awakeMinutes': awakeMinutes,
    'awakenings': awakenings,
    'hasStages': hasStages,
    'deepMinutes': ?deepMinutes,
    'remMinutes': ?remMinutes,
    'lightMinutes': ?lightMinutes,
    'source': ?source,
    if (stages.isNotEmpty) 'stages': [for (final s in stages) s.toJson()],
  };

  /// Reads a stored night; `null` when a field a night cannot do without
  /// is missing or of the wrong type. Unknown keys are ignored.
  static NightSleep? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final start = jsonMoment(json['start']);
    final end = jsonMoment(json['end']);
    final asleep = jsonInt(json['asleepMinutes']);
    if (start == null || end == null || asleep == null) return null;
    final inBed = jsonInt(json['inBedMinutes']) ?? asleep;
    return NightSleep(
      start: start,
      end: end,
      asleepFrom: jsonMoment(json['asleepFrom']) ?? start,
      asleepTo: jsonMoment(json['asleepTo']) ?? end,
      asleepMinutes: asleep,
      inBedMinutes: inBed,
      awakeMinutes: jsonInt(json['awakeMinutes']) ?? inBed - asleep,
      awakenings: jsonInt(json['awakenings']) ?? 0,
      hasStages: json['hasStages'] as bool? ?? false,
      deepMinutes: jsonInt(json['deepMinutes']),
      remMinutes: jsonInt(json['remMinutes']),
      lightMinutes: jsonInt(json['lightMinutes']),
      source: json['source'] is String ? json['source']! as String : null,
      stages: switch (json['stages']) {
        final List<Object?> list => [
          for (final item in list) ?SleepSegment.fromJson(item),
        ],
        _ => const [],
      },
    );
  }
}
