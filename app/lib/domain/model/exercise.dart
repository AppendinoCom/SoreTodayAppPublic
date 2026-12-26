import 'slot.dart';

/// Where an exercise comes from.
enum ExerciseSource {
  /// The exercise library bundled with the app.
  library,

  /// A program's own catalogue.
  program,

  /// Made by the lifter.
  own,
}

/// An exercise of the library, of a program's own catalogue or of the
/// lifter's own making.
class Exercise {
  /// [isCustom] is the short way to say `source: ExerciseSource.own`.
  const Exercise({
    required this.id,
    required this.name,
    this.englishName,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.equipment = const [],
    this.videoUrl,
    this.note,
    this.substitutionIds = const [],
    this.inputMode,
    bool isCustom = false,
    ExerciseSource? source,
    this.libraryId,
    this.instructions = const [],
    this.isArchived = false,
  }) : source =
           source ?? (isCustom ? ExerciseSource.own : ExerciseSource.program);

  factory Exercise.fromJson(Map<String, Object?> json) => Exercise(
    id: json['id']! as String,
    name: json['name']! as String,
    primaryMuscles: _strings(json['muscles']),
    secondaryMuscles: _strings(json['secondaryMuscles']),
    equipment: _strings(json['equipment']),
    videoUrl: json['video'] as String?,
    note: json['note'] as String?,
    substitutionIds: _strings(json['subs']),
    inputMode: json['input'] == null
        ? null
        : SetInputMode.fromJson(json['input'] as String?),
    isCustom: json['custom'] as bool? ?? false,
    source: json['source'] == null
        ? null
        : ExerciseSource.values.byName(json['source']! as String),
    libraryId: json['libraryId'] as String?,
    instructions: _strings(json['steps']),
    isArchived: json['archived'] as bool? ?? false,
  );

  final String id;
  final String name;

  /// The English name of a library exercise whose [name] is a translation
  /// (`translatedExercises`); `null` when [name] is the stored one.
  final String? englishName;

  /// The name as it is stored and sent, and the one rules read words from.
  /// [name] is for the lifter's eyes.
  String get storedName => englishName ?? name;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;

  /// Equipment the exercise needs, as ids of the equipment vocabulary
  /// (`domain/library/equipment.dart`); matched against a gym's equipment.
  final List<String> equipment;
  final String? videoUrl;

  /// Default coaching note; a slot may carry its own.
  final String? note;

  /// Exercises that can replace this one, best first.
  final List<String> substitutionIds;

  /// How its sets are recorded when no plan says otherwise; `null` is
  /// weight and repetitions.
  final SetInputMode? inputMode;

  final ExerciseSource source;

  /// The library exercise this one is, or was matched to by its name;
  /// `null` when the library has no such exercise.
  final String? libraryId;

  /// How to do it, step by step.
  final List<String> instructions;

  /// Made by the lifter rather than brought by a program or the library.
  bool get isCustom => source == ExerciseSource.own;

  /// Deleted by the lifter but kept for the workouts it was trained in.
  final bool isArchived;

  /// The lifter can change it (its name, muscles, equipment): one of
  /// their own that is not deleted. The library's and a program's
  /// exercises stay as they came.
  bool get canEdit => isCustom && !isArchived;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': storedName,
    if (primaryMuscles.isNotEmpty) 'muscles': primaryMuscles,
    if (secondaryMuscles.isNotEmpty) 'secondaryMuscles': secondaryMuscles,
    if (equipment.isNotEmpty) 'equipment': equipment,
    'video': ?videoUrl,
    'note': ?note,
    if (substitutionIds.isNotEmpty) 'subs': substitutionIds,
    'input': ?inputMode?.name,
    if (isCustom) 'custom': true,
    if (source == ExerciseSource.library) 'source': source.name,
    'libraryId': ?libraryId,
    if (instructions.isNotEmpty) 'steps': instructions,
    if (isArchived) 'archived': true,
  };

  /// This library exercise under its [translated] name; what is stored
  /// stays English.
  Exercise shownAs(String translated) => Exercise(
    id: id,
    name: translated,
    englishName: storedName,
    primaryMuscles: primaryMuscles,
    secondaryMuscles: secondaryMuscles,
    equipment: equipment,
    videoUrl: videoUrl,
    note: note,
    substitutionIds: substitutionIds,
    inputMode: inputMode,
    source: source,
    libraryId: libraryId,
    instructions: instructions,
    isArchived: isArchived,
  );

  Exercise copyWith({
    String? name,
    List<String>? primaryMuscles,
    List<String>? secondaryMuscles,
    List<String>? equipment,
    String? Function()? videoUrl,
    String? Function()? note,
    List<String>? substitutionIds,
    String? Function()? libraryId,
    List<String>? instructions,
  }) => Exercise(
    id: id,
    name: name ?? this.name,
    englishName: name == null ? englishName : null,
    primaryMuscles: primaryMuscles ?? this.primaryMuscles,
    secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
    equipment: equipment ?? this.equipment,
    videoUrl: videoUrl == null ? this.videoUrl : videoUrl(),
    note: note == null ? this.note : note(),
    substitutionIds: substitutionIds ?? this.substitutionIds,
    inputMode: inputMode,
    source: source,
    libraryId: libraryId == null ? this.libraryId : libraryId(),
    instructions: instructions ?? this.instructions,
    isArchived: isArchived,
  );
}

List<String> _strings(Object? value) =>
    value == null ? const [] : (value as List<Object?>).cast<String>();
