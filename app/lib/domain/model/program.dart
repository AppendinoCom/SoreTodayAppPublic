import 'effort_tracking.dart';
import 'exercise.dart';
import 'routine.dart';
import 'week_kind.dart';

export 'effort_tracking.dart';
export 'week_kind.dart';

/// A named technique of set extensions, shown in the info sheet.
class Technique {
  const Technique({required this.id, required this.name, this.description});

  factory Technique.fromJson(Map<String, Object?> json) => Technique(
    id: json['id']! as String,
    name: json['name']! as String,
    description: json['description'] as String?,
  );

  final String id;
  final String name;
  final String? description;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'description': ?description,
  };
}

/// What differs in one week from the program's base days.
class ProgramWeek {
  const ProgramWeek({
    this.label,
    this.note,
    this.dayNames = const {},
    this.order = const {},
    this.patches = const {},
    WeekKind? kind,
  }) : chosenKind = kind;

  factory ProgramWeek.fromJson(Map<String, Object?> json) => ProgramWeek(
    label: json['label'] as String?,
    note: json['note'] as String?,
    kind: WeekKind.fromJson(json['kind']),
    dayNames: _map<String>(json['dayNames']),
    order: {
      for (final entry in _map<List<Object?>>(json['order']).entries)
        entry.key: entry.value.cast<String>(),
    },
    patches: _map<Map<String, Object?>>(json['patches']),
  );

  /// Block or phase name, e.g. `Block 2 - Deload Week`.
  final String? label;
  final String? note;

  /// The kind the lifter (or the program's author) chose; `null` when none
  /// was, and the [label] decides.
  final WeekKind? chosenKind;

  /// What the week is for: the chosen kind, or else what the [label] says
  /// (`Intro Week`, `Block 2 - Deload Week`). A chosen kind always wins,
  /// so a week can be normal whatever its label.
  WeekKind get kind => chosenKind ?? weekKindOfLabel(label);

  /// Day id to the name it carries this week, when it differs.
  final Map<String, String> dayNames;

  /// Day id to its slot ids in this week's order, when it differs.
  final Map<String, List<String>> order;

  /// Slot id to a JSON merge patch of the slot's fields for this week.
  /// A `null` value removes the field.
  final Map<String, Map<String, Object?>> patches;

  Map<String, Object?> toJson() => {
    'label': ?label,
    'note': ?note,
    if (_writesKind) 'kind': chosenKind!.name,
    if (dayNames.isNotEmpty) 'dayNames': dayNames,
    if (order.isNotEmpty) 'order': order,
    if (patches.isNotEmpty) 'patches': patches,
  };

  /// A normal week stays without `kind` unless its label says otherwise.
  bool get _writesKind =>
      chosenKind != null &&
      (chosenKind != WeekKind.normal ||
          weekKindOfLabel(label) != WeekKind.normal);
}

/// Which program day falls on a weekday (1 = Monday); `null` is a rest day.
class ScheduleEntry {
  const ScheduleEntry({required this.weekday, this.dayId});

  factory ScheduleEntry.fromJson(Map<String, Object?> json) => ScheduleEntry(
    weekday: json['weekday']! as int,
    dayId: json['day'] as String?,
  );

  final int weekday;
  final String? dayId;

  Map<String, Object?> toJson() => {'weekday': weekday, 'day': ?dayId};
}

/// Routines arranged into a repeating cycle of days, optionally over weeks
/// that change the plan. A program with no [weeks] is a plain split.
class Program {
  const Program({
    required this.id,
    required this.name,
    this.version,
    this.shortDescription,
    this.description,
    this.techniques = const [],
    this.exercises = const [],
    this.days = const [],
    this.weeks = const [],
    this.schedule = const [],
    this.effort,
  });

  factory Program.fromJson(Map<String, Object?> json) => Program(
    id: json['id']! as String,
    name: json['name']! as String,
    version: json['version'] as String?,
    shortDescription: json['shortDescription'] as String?,
    description: json['description'] as String?,
    techniques: _list(json['techniques'], Technique.fromJson),
    exercises: _list(json['exercises'], Exercise.fromJson),
    days: _list(json['days'], Routine.fromJson),
    weeks: _list(json['weeks'], ProgramWeek.fromJson),
    schedule: _list(json['schedule'], ScheduleEntry.fromJson),
    effort: EffortTracking.fromJson(json['effort']),
  );

  /// Version of the program file format.
  static const schema = 3;

  final String id;
  final String name;
  final String? version;
  final String? shortDescription;
  final String? description;
  final List<Technique> techniques;

  /// Exercises the program brings along, substitutions included.
  final List<Exercise> exercises;

  /// The cycle of days; its length need not be seven.
  final List<Routine> days;
  final List<ProgramWeek> weeks;
  final List<ScheduleEntry> schedule;

  /// Whether the program's workouts track effort (RIR/RPE) whatever the
  /// app's setting says; `null` follows the setting.
  final EffortTracking? effort;

  /// The same program with another exercise catalogue.
  Program withExercises(List<Exercise> exercises) => Program(
    id: id,
    name: name,
    version: version,
    shortDescription: shortDescription,
    description: description,
    techniques: techniques,
    exercises: exercises,
    days: days,
    weeks: weeks,
    schedule: schedule,
    effort: effort,
  );

  /// The same program tracking effort by [effort] (`null`: the setting).
  Program withEffort(EffortTracking? effort) => Program(
    id: id,
    name: name,
    version: version,
    shortDescription: shortDescription,
    description: description,
    techniques: techniques,
    exercises: exercises,
    days: days,
    weeks: weeks,
    schedule: schedule,
    effort: effort,
  );

  Map<String, Object?> toJson() => {
    'schema': schema,
    'id': id,
    'name': name,
    'version': ?version,
    'shortDescription': ?shortDescription,
    'description': ?description,
    if (schedule.isNotEmpty) 'schedule': [for (final e in schedule) e.toJson()],
    if (techniques.isNotEmpty)
      'techniques': [for (final t in techniques) t.toJson()],
    if (exercises.isNotEmpty)
      'exercises': [for (final e in exercises) e.toJson()],
    'days': [for (final day in days) day.toJson()],
    if (weeks.isNotEmpty) 'weeks': [for (final week in weeks) week.toJson()],
    'effort': ?effort?.name,
  };
}

Map<String, T> _map<T>(Object? value) => value == null
    ? const {}
    : (value as Map<String, Object?>).cast<String, T>();

List<T> _list<T>(Object? value, T Function(Map<String, Object?>) fromJson) => [
  for (final item in (value as List<Object?>? ?? const []))
    fromJson(item! as Map<String, Object?>),
];
