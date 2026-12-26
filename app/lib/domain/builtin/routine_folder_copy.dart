import '../model/exercise.dart';
import '../model/program.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../routine_folders/routine_shelf.dart';

/// A folder of routines of the catalogue made the lifter's own: a new
/// folder and its routines in their order.
class RoutineFolderCopy {
  const RoutineFolderCopy({required this.folder, required this.routines});

  final RoutineFolder folder;
  final List<Routine> routines;
}

/// The lifter's own copy of [source], a folder of routines from the
/// catalogue, which has the format of a program without weeks.
///
/// Everything in it has a new id, so one added again stands next to the
/// first and changes nothing of it, whatever the lifter made of that one.
/// Its name gets a number where one of [folderNames] has it already.
RoutineFolderCopy copyOfRoutineFolder(
  Program source, {
  required Iterable<String> folderNames,
  required String Function() newId,
}) => RoutineFolderCopy(
  folder: RoutineFolder(
    id: newId(),
    name: unusedName(source.name, folderNames),
  ),
  routines: [for (final day in source.days) _copyOf(source, day, newId: newId)],
);

/// The lifter's own copy of one routine of [source], the day [dayId]. Away
/// from its folder a name like `Full Body #1` says little, so the note
/// starts with the folder's. [routineNames] are taken.
Routine copyOfFolderRoutine(
  Program source,
  String dayId, {
  required Iterable<String> routineNames,
  required String Function() newId,
}) {
  final day = source.days.firstWhere((each) => each.id == dayId);
  final copy = _copyOf(source, day, newId: newId);
  return copy
      .copyWith(name: unusedName(day.name, routineNames))
      .withNote([source.name, ?day.note].join('\n'));
}

/// [name], or `[name] (2)` and so on where [taken] has it.
String unusedName(String name, Iterable<String> taken) {
  final names = {for (final each in taken) each.trim().toLowerCase()};
  var free = name;
  for (var number = 2; names.contains(free.toLowerCase()); number++) {
    free = '$name ($number)';
  }
  return free;
}

/// The exercises [routine] plans and offers instead, out of [source].
List<Exercise> exercisesOfRoutine(Routine routine, Program source) {
  final ids = {
    for (final slot in routine.slots) ...[
      slot.exerciseId,
      ...?slot.substitutionIds,
    ],
  };
  return [
    for (final exercise in source.exercises)
      if (ids.contains(exercise.id)) exercise,
  ];
}

Routine _copyOf(
  Program source,
  Routine day, {
  required String Function() newId,
}) {
  final exercises = {for (final each in source.exercises) each.id: each};
  final techniques = {for (final each in source.techniques) each.id: each};
  return day.copyWith(
    id: newId(),
    origin: source.id,
    slots: [
      for (final slot in day.slots)
        _selfContained(
          slot,
          exercises[slot.exerciseId],
          techniques[slot.techniqueId],
          id: newId(),
        ),
    ],
  );
}

/// [slot] saying itself all that the folder says about it.
///
/// A routine has no program to look things up in. The app keeps one
/// exercise per id with the note and the substitutions of whoever brought
/// it first, so the slot carries its own; and nothing else would explain
/// its technique, so the note does.
Slot _selfContained(
  Slot slot,
  Exercise? exercise,
  Technique? technique, {
  required String id,
}) {
  final note = [
    slot.note ?? exercise?.note ?? '',
    if (technique != null) [technique.name, ?technique.description].join(': '),
  ].where((part) => part.isNotEmpty).join('\n\n');
  return Slot.fromJson({
    ...slot.toJson(),
    'id': id,
    'note': note,
    'subs': slot.substitutionIds ?? exercise?.substitutionIds ?? const [],
  });
}
