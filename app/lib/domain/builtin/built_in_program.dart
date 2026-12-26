import '../model/program.dart';
import '../plan/day_range.dart';
import 'built_in_collections.dart';
import 'program_categories.dart';

export 'built_in_collections.dart';

/// The name of the index among the files of a collection.
const builtInIndexFile = 'index.json';

/// A full program that comes with the app, or a folder of routines in the
/// same format without weeks, as its index lists it: enough to show it in a
/// list without reading the program file.
class BuiltInProgram {
  const BuiltInProgram({
    required this.id,
    required this.name,
    required this.file,
    required this.daysPerWeek,
    required this.weekCount,
    this.cycleDays,
    this.collection = '',
    this.summary,
    this.version,
    this.formerIds = const [],
    this.publicCopy,
    this.categories = const ProgramCategories(),
  });

  factory BuiltInProgram.fromJson(
    Map<String, Object?> json, {
    required String collection,
  }) => BuiltInProgram(
    id: json['id']! as String,
    name: json['name']! as String,
    file: json['file']! as String,
    collection: collection,
    daysPerWeek: DayRange(
      json['daysPerWeek']! as int,
      json['daysPerWeekMost'] as int?,
    ),
    weekCount: json['weeks']! as int,
    cycleDays: json['cycleDays'] as int?,
    summary: json['summary'] as String?,
    version: json['version'] as String?,
    formerIds: [
      for (final id in (json['formerIds'] as List<Object?>? ?? const []))
        id! as String,
    ],
    publicCopy: json['publicCopy'] as String?,
    categories: ProgramCategories.fromJson(json),
  );

  /// The id of the program and of the lifter's copy of it.
  final String id;
  final String name;

  /// The program file, next to the index of its [collection].
  final String file;

  /// The folder it comes from, one of [builtInCollections].
  final String collection;

  /// How many days a week it trains. The index has one number, and
  /// `daysPerWeekMost` next to it where the weeks differ.
  final DayRange daysPerWeek;
  final int weekCount;

  /// How many days a week of the plan takes where it is not seven (see
  /// [cycleDaysOf]).
  final int? cycleDays;
  final String? summary;
  final String? version;

  /// Ids the same program had before, e.g. in the app this one replaces:
  /// a copy stored under one of them is the lifter's copy of this program.
  final List<String> formerIds;

  /// The id of the public plan made of this one: the same training in
  /// other words.
  final String? publicCopy;
  final ProgramCategories categories;

  bool get isRoutineFolder => categories.type == ProgramType.routines;

  /// Where the program file is among the app's assets.
  String get asset => '$collection/$file';

  /// Every id a lifter's copy of this program may be stored under.
  Set<String> get ids => {id, ...formerIds};

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'file': file,
    'summary': ?summary,
    'version': ?version,
    'daysPerWeek': daysPerWeek.fewest,
    if (daysPerWeek.isRange) 'daysPerWeekMost': daysPerWeek.most,
    'weeks': weekCount,
    'cycleDays': ?cycleDays,
    ...categories.toJson(),
    if (formerIds.isNotEmpty) 'formerIds': formerIds,
    'publicCopy': ?publicCopy,
  };
}

/// The index of the built-in programs and folders of routines.
class BuiltInIndex {
  const BuiltInIndex(this.entries);

  factory BuiltInIndex.fromJson(
    Map<String, Object?> json, {
    required String collection,
  }) => BuiltInIndex([
    for (final program in (json['programs'] as List<Object?>? ?? const []))
      BuiltInProgram.fromJson(
        program! as Map<String, Object?>,
        collection: collection,
      ),
  ]);

  /// The entries of several collections as one list. An id two of them
  /// have is the first one's. A plan is there next to its public copy;
  /// which of the two the lifter sees is up to `offersToShow`.
  factory BuiltInIndex.merged(Iterable<BuiltInIndex> indexes) {
    final entries = <String, BuiltInProgram>{};
    for (final index in indexes) {
      for (final entry in index.entries) {
        entries.putIfAbsent(entry.id, () => entry);
      }
    }
    return BuiltInIndex([...entries.values]);
  }

  /// Everything the collections have, whatever its type.
  final List<BuiltInProgram> entries;

  /// What the lifter follows as a program. A folder of routines is none:
  /// it has no weeks and no place in the calendar.
  List<BuiltInProgram> get programs => [
    for (final entry in entries)
      if (!entry.isRoutineFolder) entry,
  ];

  /// The folders of routines, to be added with `copyOfRoutineFolder`.
  List<BuiltInProgram> get routineFolders => [
    for (final entry in entries)
      if (entry.isRoutineFolder) entry,
  ];

  Map<String, Object?> toJson() => {
    'programs': [for (final entry in entries) entry.toJson()],
  };
}

/// The index entry of [program], read from the program itself.
BuiltInProgram builtInEntryOf(
  Program program, {
  required String file,
  required String collection,
  required ProgramCategories categories,
  List<String> formerIds = const [],
  String? publicCopy,
}) => BuiltInProgram(
  id: program.id,
  name: program.name,
  file: file,
  collection: collection,
  summary: program.shortDescription,
  version: program.version,
  daysPerWeek: daysPerWeekOf(program),
  weekCount: program.weeks.length,
  cycleDays: cycleDaysOf(program),
  formerIds: formerIds,
  publicCopy: publicCopy,
  categories: categories.withEquipment(plannedEquipmentOf(program)),
);

/// What the exercises [program] plans need, the most used first. An
/// exercise the library does not know adds nothing.
List<String> plannedEquipmentOf(Program program) {
  final exercises = {for (final each in program.exercises) each.id: each};
  final counts = <String, int>{};
  for (final day in program.days) {
    for (final slot in day.slots) {
      for (final item in exercises[slot.exerciseId]?.equipment ?? const []) {
        counts[item as String] = (counts[item] ?? 0) + 1;
      }
    }
  }
  return counts.keys.toList()..sort((a, b) {
    final byCount = counts[b]!.compareTo(counts[a]!);
    return byCount != 0 ? byCount : a.compareTo(b);
  });
}

/// The id under which the lifter already keeps [program], among the ids
/// of their stored programs; `null` when they do not have it yet.
String? ownedCopyOf(BuiltInProgram program, Iterable<String> storedIds) {
  final ids = program.ids;
  return storedIds.where(ids.contains).firstOrNull;
}
