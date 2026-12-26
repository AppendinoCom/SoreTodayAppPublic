import '../profile/training_profile.dart';

/// What kind of plan an entry of the catalogue is.
enum ProgramType {
  /// A full program whose weeks differ.
  program,

  /// A program for one muscle group, run next to other training.
  specialization,

  /// A folder of routines without weeks.
  routines,
}

/// Whom the source wrote the program for; [all] unless it says otherwise.
enum ProgramAudience { all, women, men }

/// What the program is for.
enum ProgramGoal {
  hypertrophy,

  /// Strength and size together.
  powerbuilding,

  /// The strength of a single lift.
  oneLift,

  /// Getting back after a break.
  comeback,
  shortOnTime,
}

/// How the program splits the body into days.
enum ProgramSplit { fullBody, upperLower, pushPullLegs, bodyPart }

/// Who may get the program: only its owner, or everyone. A public release
/// carries nothing marked [owner].
enum ProgramVisibility { owner, everyone }

/// Where a program belongs in the catalogue (docs/PROGRAM_CATALOG.md).
class ProgramCategories {
  const ProgramCategories({
    this.type = ProgramType.program,
    this.levels = const [],
    this.audience = ProgramAudience.all,
    this.goals = const [],
    this.splits = const [],
    this.equipment = const [],
    this.visibility = ProgramVisibility.owner,
  });

  /// What [json] leaves out is unknown, and a program that does not say who
  /// may get it is its owner's alone.
  factory ProgramCategories.fromJson(Map<String, Object?> json) =>
      ProgramCategories(
        type: _one(ProgramType.values, json['type']) ?? ProgramType.program,
        levels: _all(ExperienceLevel.values, json['levels']),
        audience:
            _one(ProgramAudience.values, json['audience']) ??
            ProgramAudience.all,
        goals: _all(ProgramGoal.values, json['goals']),
        splits: _all(ProgramSplit.values, json['split']),
        equipment: _texts(json['equipment']),
        visibility:
            _one(ProgramVisibility.values, json['visibility']) ??
            ProgramVisibility.owner,
      );

  final ProgramType type;

  /// One level or more; empty when it is not known.
  final List<ExperienceLevel> levels;
  final ProgramAudience audience;
  final List<ProgramGoal> goals;

  /// More than one for a program that mixes them, e.g. a full body day
  /// followed by upper and lower.
  final List<ProgramSplit> splits;

  /// What the planned exercises need, in the words of the exercise library.
  final List<String> equipment;
  final ProgramVisibility visibility;

  ProgramCategories withEquipment(List<String> equipment) =>
      _with(equipment: equipment);

  /// The same place in the catalogue, open to everyone.
  ProgramCategories forEveryone() =>
      _with(visibility: ProgramVisibility.everyone);

  ProgramCategories _with({
    List<String>? equipment,
    ProgramVisibility? visibility,
  }) => ProgramCategories(
    type: type,
    levels: levels,
    audience: audience,
    goals: goals,
    splits: splits,
    equipment: equipment ?? this.equipment,
    visibility: visibility ?? this.visibility,
  );

  Map<String, Object?> toJson() => {
    'type': type.name,
    'levels': _names(levels),
    'audience': audience.name,
    'goals': _names(goals),
    'split': _names(splits),
    'equipment': equipment,
    'visibility': visibility.name,
  };
}

T? _one<T extends Enum>(List<T> values, Object? name) =>
    name == null ? null : values.byName(name as String);

List<T> _all<T extends Enum>(List<T> values, Object? names) => [
  for (final name in _texts(names)) values.byName(name),
];

List<String> _texts(Object? values) =>
    (values as List<Object?>? ?? const []).cast<String>();

List<String> _names(List<Enum> values) => [
  for (final value in values) value.name,
];
