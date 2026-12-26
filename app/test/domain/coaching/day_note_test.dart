import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/coaching/day_note.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

DayNote _note(String id, CalendarDay day, int hour, {bool read = false}) =>
    DayNote(
      id: id,
      day: day,
      body: id,
      writtenAt: DateTime.utc(2026, 12, 20, hour),
      readAt: read ? DateTime.utc(2026, 12, 21) : null,
    );

void main() {
  final monday = CalendarDay(2026, 12, 21);
  final tuesday = CalendarDay(2026, 12, 22);

  test('a day shows only its notes, unread first, then oldest first', () {
    final notes = [
      _note('read-early', monday, 7, read: true),
      _note('unread-late', monday, 9),
      _note('other-day', tuesday, 6),
      _note('unread-early', monday, 8),
    ];
    expect(
      [for (final n in notesOfDay(notes, monday)) n.id],
      ['unread-early', 'unread-late', 'read-early'],
    );
  });

  test('a day without notes has none', () {
    expect(notesOfDay([_note('a', monday, 7)], tuesday), isEmpty);
  });
}
