import '../week_plan/calendar_day.dart';
import 'day_note.dart';

/// A client's workouts, planned sessions and the coach's day notes between
/// two days (`GET /v1/coach/clients/{id}/calendar`), as the coach sees them.
class ClientCalendar {
  const ClientCalendar({
    required this.workouts,
    required this.planned,
    required this.notes,
  });

  static ClientCalendar fromWire(Map<String, Object?> json) => ClientCalendar(
    workouts: [
      for (final item in _maps(json['workouts'])) ClientWorkout.fromWire(item),
    ],
    planned: [
      for (final item in _maps(json['planned'])) PlannedItem.fromWire(item),
    ],
    notes: [for (final item in _maps(json['notes'])) dayNoteFromWire(item)],
  );

  final List<ClientWorkout> workouts;
  final List<PlannedItem> planned;
  final List<DayNote> notes;

  /// The seven days of the week from [weekStart], each with what was
  /// planned, done and noted on it.
  List<ClientDay> week(CalendarDay weekStart) => [
    for (var offset = 0; offset < 7; offset++) _day(weekStart.addDays(offset)),
  ];

  /// What was planned, done and noted on [day].
  ClientDay day(CalendarDay day) => _day(day);

  ClientDay _day(CalendarDay day) => ClientDay(
    day: day,
    planned: [
      for (final item in planned)
        if (item.day == day) item,
    ],
    workouts: [
      for (final workout in workouts)
        if (workout.day == day) workout,
    ],
    notes: notesOfDay(notes, day),
  );

  /// Finished workouts, newest first, at most [limit].
  List<ClientWorkout> recent({int limit = 8}) => ([
    for (final workout in workouts)
      if (workout.finished) workout,
  ]..sort((a, b) => b.startedAt.compareTo(a.startedAt))).take(limit).toList();
}

class ClientDay {
  const ClientDay({
    required this.day,
    required this.planned,
    required this.workouts,
    required this.notes,
  });

  final CalendarDay day;
  final List<PlannedItem> planned;
  final List<ClientWorkout> workouts;
  final List<DayNote> notes;
}

class ClientWorkout {
  const ClientWorkout({
    required this.id,
    required this.title,
    required this.day,
    required this.startedAt,
    required this.finished,
  });

  static ClientWorkout fromWire(Map<String, Object?> json) => ClientWorkout(
    id: json['id']! as String,
    title: json['title']! as String,
    day: CalendarDay.parse(json['day']! as String),
    startedAt: DateTime.parse(json['started_at']! as String),
    finished: json['finished'] == true,
  );

  final String id;
  final String title;
  final CalendarDay day;
  final DateTime startedAt;
  final bool finished;
}

/// A session of the client's weekly plan: strength, cardio or rest.
class PlannedItem {
  const PlannedItem({
    required this.id,
    required this.day,
    required this.kind,
    this.title,
    this.document = const {},
    this.sortOrder = 0,
  });

  static PlannedItem fromWire(Map<String, Object?> json) {
    final document = json['document'];
    final title = document is Map ? document['title'] : null;
    return PlannedItem(
      id: json['id']! as String,
      day: CalendarDay.parse(json['day']! as String),
      kind: json['kind'] as String? ?? 'strength',
      title: title is String && title.trim().isNotEmpty ? title.trim() : null,
      document: document is Map ? document.cast<String, Object?>() : const {},
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final CalendarDay day;
  final String kind;
  final String? title;

  /// The session as stored; a change keeps what the app does not edit.
  final Map<String, Object?> document;
  final int sortOrder;

  bool get rest => kind == 'rest';
}

/// The weeks that show the month of [anyDay], Monday first: from the
/// Monday on or before its first day to the Sunday on or after its last.
List<List<CalendarDay>> monthWeeks(CalendarDay anyDay) {
  final first = CalendarDay(anyDay.year, anyDay.month, 1);
  final last = CalendarDay(anyDay.year, anyDay.month + 1, 1).addDays(-1);
  return [
    for (
      var monday = first.weekStart;
      !monday.isAfter(last);
      monday = monday.addDays(7)
    )
      monday.week,
  ];
}

/// A note a coach keeps about a client; the client never sees it.
class PrivateNote {
  const PrivateNote({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  static PrivateNote fromWire(Map<String, Object?> json) => PrivateNote(
    id: json['id']! as String,
    body: json['body']! as String,
    createdAt: DateTime.parse(json['created_at']! as String),
    updatedAt: DateTime.parse(json['updated_at']! as String),
  );

  final String id;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// A day note as the API sends it.
DayNote dayNoteFromWire(Map<String, Object?> json) => DayNote(
  id: json['id']! as String,
  day: CalendarDay.parse(json['day']! as String),
  body: json['body']! as String,
  plannedSessionId: json['planned_session_id'] as String?,
  authorName: json['author_name'] as String?,
  writtenAt: DateTime.parse(json['written_at']! as String),
  readAt: json['read_at'] is String
      ? DateTime.parse(json['read_at']! as String)
      : null,
);

Iterable<Map<String, Object?>> _maps(Object? value) =>
    (value as List? ?? const []).map(
      (item) => (item as Map).cast<String, Object?>(),
    );
