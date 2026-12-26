import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/coaching/day_note.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../providers.dart';
import 'day_note_repository.dart';

final dayNoteRepositoryProvider = Provider<DayNoteRepository>(
  (ref) => DayNoteRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// The coach's notes from the first to the last day given; read again
/// after a sync brings changes (`dataEpochProvider`) and after a note is
/// marked read ([markDayNoteRead]).
final dayNotesBetweenProvider = FutureProvider.autoDispose
    .family<List<DayNote>, (CalendarDay, CalendarDay)>((ref, range) {
      ref.watch(dataEpochProvider);
      return ref.watch(dayNoteRepositoryProvider).between(range.$1, range.$2);
    });

/// Marks the note read on the device; the next sync tells the coach.
Future<void> markDayNoteRead(WidgetRef ref, String id) async {
  await ref.read(dayNoteRepositoryProvider).markRead(id);
  ref.invalidate(dayNotesBetweenProvider);
}

/// The coach's notes for [day], unread first.
final dayNotesOfDayProvider = Provider.autoDispose
    .family<List<DayNote>, CalendarDay>((ref, day) {
      final notes = ref.watch(dayNotesBetweenProvider((day, day))).value;
      return notesOfDay(notes ?? const [], day);
    });
