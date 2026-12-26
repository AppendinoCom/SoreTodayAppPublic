/// The setting that holds the ids of the folders collapsed on this device
/// (a JSON list). It stays on the device: another phone may keep other
/// folders open.
const collapsedFoldersKey = 'routineFolders.collapsed';

/// A named folder of the lifter's own routines. Routines of a program stay
/// with their program; folders only hold routines outside any program.
class RoutineFolder {
  const RoutineFolder({required this.id, required this.name});

  factory RoutineFolder.fromJson(Map<String, Object?> json) =>
      RoutineFolder(id: json['id']! as String, name: json['name']! as String);

  final String id;
  final String name;

  RoutineFolder renamed(String name) => RoutineFolder(id: id, name: name);

  Map<String, Object?> toJson() => {'id': id, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is RoutineFolder && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// A routine and the folder it is filed in; `null` for none.
class FiledRoutine {
  const FiledRoutine(this.routineId, this.folderId);

  final String routineId;
  final String? folderId;

  @override
  bool operator ==(Object other) =>
      other is FiledRoutine &&
      other.routineId == routineId &&
      other.folderId == folderId;

  @override
  int get hashCode => Object.hash(routineId, folderId);

  @override
  String toString() => '$routineId@${folderId ?? '-'}';
}

/// How the lifter keeps their routines: the folders in their order, and
/// every routine in its order with the folder it is in.
///
/// A routine whose folder is not among [folders] (deleted on another
/// device, not synced yet) counts as unfiled.
class RoutineShelf {
  RoutineShelf({
    required List<RoutineFolder> folders,
    required List<FiledRoutine> routines,
  }) : folders = List.unmodifiable(folders),
       routines = List.unmodifiable(_known(folders, routines));

  final List<RoutineFolder> folders;

  /// Folders first, in their order, then the unfiled routines.
  final List<FiledRoutine> routines;

  static List<FiledRoutine> _known(
    List<RoutineFolder> folders,
    List<FiledRoutine> routines,
  ) {
    final ids = {for (final folder in folders) folder.id};
    final filed = [
      for (final routine in routines)
        ids.contains(routine.folderId)
            ? routine
            : FiledRoutine(routine.routineId, null),
    ];
    return [
      for (final folder in folders)
        ...filed.where((routine) => routine.folderId == folder.id),
      ...filed.where((routine) => routine.folderId == null),
    ];
  }

  /// The ids of the routines in [folderId] (`null`: the unfiled ones).
  List<String> routinesIn(String? folderId) => [
    for (final routine in routines)
      if (routine.folderId == folderId) routine.routineId,
  ];

  /// The folder [routineId] is in; `null` for none or an unknown routine.
  String? folderOf(String routineId) {
    for (final routine in routines) {
      if (routine.routineId == routineId) return routine.folderId;
    }
    return null;
  }

  /// The name of the folder each filed routine is in, by routine id.
  Map<String, String> get folderNames {
    final names = {for (final folder in folders) folder.id: folder.name};
    return {
      for (final routine in routines)
        routine.routineId: ?names[routine.folderId],
    };
  }

  /// [routineId] moved to the end of [folderId] (`null`: unfiled).
  RoutineShelf moveToFolder(String routineId, String? folderId) {
    final rest = routines.where((r) => r.routineId != routineId).toList();
    if (rest.length == routines.length) return this;
    return RoutineShelf(
      folders: folders,
      routines: [...rest, FiledRoutine(routineId, folderId)],
    );
  }

  /// Without [folderId]; its routines stay, unfiled, after the others.
  RoutineShelf withoutFolder(String folderId) => RoutineShelf(
    folders: [
      for (final folder in folders)
        if (folder.id != folderId) folder,
    ],
    routines: [
      for (final routine in routines)
        if (routine.folderId != folderId) routine,
      for (final routine in routines)
        if (routine.folderId == folderId) FiledRoutine(routine.routineId, null),
    ],
  );

  @override
  bool operator ==(Object other) =>
      other is RoutineShelf &&
      _sameList(other.folders, folders) &&
      _sameList(other.routines, routines);

  @override
  int get hashCode => Object.hash(Object.hashAll(folders), routines.length);

  @override
  String toString() => 'RoutineShelf(${folders.map((f) => f.id)}, $routines)';
}

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
