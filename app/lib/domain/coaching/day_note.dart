import '../week_plan/calendar_day.dart';

/// A coach's note for one day of the lifter, or for one planned session of
/// that day (docs/adr/0005-coach-features.md). The lifter reads it and
/// marks it read; only the coach changes it.
class DayNote {
  const DayNote({
    required this.id,
    required this.day,
    required this.body,
    required this.writtenAt,
    this.plannedSessionId,
    this.authorName,
    this.readAt,
  });

  final String id;
  final CalendarDay day;
  final String body;

  /// The planned session of [day] the note is about; `null` for the day.
  final String? plannedSessionId;

  /// The coach's name when they wrote the note.
  final String? authorName;
  final DateTime writtenAt;

  /// When the lifter marked it read; `null` while unread.
  final DateTime? readAt;

  bool get isRead => readAt != null;
}

/// The notes of [day] from [notes], unread first, then oldest first.
List<DayNote> notesOfDay(Iterable<DayNote> notes, CalendarDay day) =>
    [
      for (final note in notes)
        if (note.day == day) note,
    ]..sort((a, b) {
      if (a.isRead != b.isRead) return a.isRead ? 1 : -1;
      return a.writtenAt.compareTo(b.writtenAt);
    });
