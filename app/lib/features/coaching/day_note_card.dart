import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/coaching/day_note_providers.dart';
import '../../data/providers.dart';
import '../../domain/coaching/day_note.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/run_widgets.dart';

String _from(AppLocalizations l10n, DayNote note) => note.authorName == null
    ? l10n.dayNoteFromCoach
    : l10n.dayNoteFrom(note.authorName!);

/// A coach's note for a day: who wrote it and what, and a way to mark it
/// read. Marked read, it stays, quieter.
class DayNoteCard extends ConsumerWidget {
  const DayNoteCard({required this.note, super.key});

  final DayNote note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SurfaceCard(
      key: ValueKey('day_note_${note.id}'),
      color: note.isRead ? null : c.acl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.chat_bubble_outline_rounded, size: 18, color: c.acd),
              const SizedBox(width: 8),
              Expanded(child: Eyebrow(_from(l10n, note))),
              if (note.isRead)
                Row(
                  children: [
                    Icon(Icons.done_rounded, size: 16, color: c.mu),
                    const SizedBox(width: 4),
                    Text(
                      l10n.dayNoteRead,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(note.body, style: AppText.bodyLg.copyWith(color: c.tx)),
          if (!note.isRead) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: ValueKey('day_note_read_${note.id}'),
                onPressed: () => markDayNoteRead(ref, note.id),
                icon: const Icon(Icons.done_rounded, size: 18),
                label: Text(l10n.dayNoteMarkRead),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Today's notes from the coach, above the rest of Today; nothing when
/// there are none.
class TodayDayNotes extends ConsumerWidget {
  const TodayDayNotes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final notes = ref.watch(dayNotesOfDayProvider(today));
    if (notes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final note in notes) ...[
          DayNoteCard(note: note),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// A note in a day of the week plan: short, the whole text on a tap.
class DayNoteLine extends StatelessWidget {
  const DayNoteLine({required this.note, super.key});

  final DayNote note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return InkWell(
      key: ValueKey('day_note_line_${note.id}'),
      borderRadius: BorderRadius.circular(AppRadii.cardSm),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        builder: (context) => _DayNoteSheet(note: note),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: note.isRead ? null : c.acl,
          border: Border.all(color: note.isRead ? c.divider : c.bds),
          borderRadius: BorderRadius.circular(AppRadii.cardSm),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.chat_bubble_outline_rounded, size: 16, color: c.acd),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                note.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                semanticsLabel: '${_from(l10n, note)}: ${note.body}',
                style: AppText.bodySm.copyWith(color: c.tx),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The whole note in a sheet, as it is now: marked read here, it says so.
class _DayNoteSheet extends ConsumerWidget {
  const _DayNoteSheet({required this.note});

  final DayNote note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref
        .watch(dayNotesOfDayProvider(note.day))
        .where((each) => each.id == note.id)
        .firstOrNull;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        // Only as tall as the note; the sheet would stretch it otherwise.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [DayNoteCard(note: now ?? note)],
        ),
      ),
    );
  }
}
