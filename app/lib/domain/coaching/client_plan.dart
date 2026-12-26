import '../week_plan/calendar_day.dart';

/// One day of a program or a routine as the coach reads it: the exercises
/// in order and how many sets each has.
class PlanDayView {
  const PlanDayView({
    required this.id,
    required this.name,
    required this.slots,
  });

  static PlanDayView fromDocument(Map<String, Object?> document) => PlanDayView(
    id: document['id'] as String? ?? '',
    name: document['name'] as String? ?? '',
    slots: [
      for (final slot in _maps(document['slots']))
        if (slot['exercise'] is String)
          (
            exerciseId: slot['exercise']! as String,
            sets: (slot['sets'] as List? ?? const []).length,
          ),
    ],
  );

  final String id;
  final String name;
  final List<({String exerciseId, int sets})> slots;
}

/// A program in a client's account, with its run when the client follows
/// or followed it.
class ClientProgram {
  const ClientProgram({
    required this.id,
    required this.name,
    required this.days,
    required this.weeks,
    this.run,
  });

  static ClientProgram fromWire(Map<String, Object?> json) {
    final document = _map(json['document']);
    final run = json['run'];
    return ClientProgram(
      id: json['id']! as String,
      name: json['name'] as String? ?? document['name'] as String? ?? '',
      days: [
        for (final day in _maps(document['days']))
          PlanDayView.fromDocument(day),
      ],
      weeks: (document['weeks'] as List? ?? const []).length,
      run: run is Map ? ProgramRunState.fromWire(run.cast()) : null,
    );
  }

  final String id;
  final String name;
  final List<PlanDayView> days;
  final int weeks;
  final ProgramRunState? run;
}

/// Where a client stands in a program.
class ProgramRunState {
  const ProgramRunState({
    required this.programId,
    required this.cycle,
    required this.active,
    required this.startedAt,
    this.programName,
    this.pausedAt,
    this.nextWeek,
  });

  static ProgramRunState fromWire(Map<String, Object?> json) => ProgramRunState(
    programId: json['program_id'] as String? ?? json['id']! as String,
    programName: json['program_name'] as String?,
    cycle: (json['cycle'] as num?)?.toInt() ?? 1,
    active: json['is_active'] == true,
    startedAt: DateTime.parse(json['started_at']! as String),
    pausedAt: json['paused_at'] is String
        ? DateTime.parse(json['paused_at']! as String)
        : null,
    nextWeek: (json['next_week_number'] as num?)?.toInt(),
  );

  final String programId;
  final String? programName;
  final int cycle;
  final bool active;
  final DateTime startedAt;
  final DateTime? pausedAt;
  final int? nextWeek;

  bool get paused => pausedAt != null;

  /// Set to start on a later day than [today] (a start chosen ahead).
  bool startsAfter(CalendarDay today) =>
      CalendarDay.parse(startedAt.toUtc().toIso8601String().substring(0, 10))
          .isAfter(today);
}

class ClientRoutine {
  const ClientRoutine({
    required this.id,
    required this.name,
    required this.day,
    this.folderId,
  });

  static ClientRoutine fromWire(Map<String, Object?> json) {
    final document = _map(json['document']);
    return ClientRoutine(
      id: json['id']! as String,
      name: json['name'] as String? ?? document['name'] as String? ?? '',
      folderId: json['folder_id'] as String?,
      day: PlanDayView.fromDocument(document),
    );
  }

  final String id;
  final String name;
  final String? folderId;
  final PlanDayView day;
}

class ClientFolder {
  const ClientFolder({required this.id, required this.name});

  static ClientFolder fromWire(Map<String, Object?> json) => ClientFolder(
    id: json['id']! as String,
    name: json['name'] as String? ?? '',
  );

  final String id;
  final String name;
}

/// Everything a client trains from: programs, routines and folders.
class ClientPlan {
  const ClientPlan({
    required this.programs,
    required this.routines,
    required this.folders,
    this.firstWeekday,
  });

  final List<ClientProgram> programs;
  final List<ClientRoutine> routines;
  final List<ClientFolder> folders;

  /// Where the client's weeks begin (1 Monday … 7 Sunday), from their
  /// synced `calendar.firstWeekday`; `null` when it is not known.
  final int? firstWeekday;

  /// The program the client follows now, if any.
  ClientProgram? get following {
    for (final program in programs) {
      if (program.run?.active ?? false) return program;
    }
    return null;
  }

  /// The name of the folder each filed routine is in, by routine id.
  Map<String, String> get folderNames {
    final names = {for (final folder in folders) folder.id: folder.name};
    return {
      for (final routine in routines) routine.id: ?names[routine.folderId],
    };
  }

  List<ClientRoutine> inFolder(String? folderId) => [
    for (final routine in routines)
      if (routine.folderId == folderId) routine,
  ];
}

Iterable<Map<String, Object?>> _maps(Object? value) =>
    (value as List? ?? const []).whereType<Map<Object?, Object?>>().map(
      (item) => item.cast<String, Object?>(),
    );

Map<String, Object?> _map(Object? value) =>
    value is Map ? value.cast<String, Object?>() : const {};
