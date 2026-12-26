import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/theme.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../domain/coaching/day_note.dart';
import '../../../domain/coaching/client_calendar.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import '../../program/editor/editor_parts.dart';
import 'client_summary_card.dart';

/// What the coach did in a note sheet: kept [text], or deleted the note.
sealed class NoteEdit {
  const NoteEdit();
}

class NoteKept extends NoteEdit {
  const NoteKept(this.text);
  final String text;
}

class NoteDeleted extends NoteEdit {
  const NoteDeleted();
}

/// Asks for a note; offers deleting one that exists. `null` when left.
Future<NoteEdit?> showCoachNoteSheet(
  BuildContext context, {
  required String title,
  required String hint,
  required String deleteLabel,
  String? initial,
}) => showEditorSheet<NoteEdit>(
  context,
  (context) => _CoachNoteSheet(
    title: title,
    hint: hint,
    deleteLabel: deleteLabel,
    initial: initial,
  ),
);

class _CoachNoteSheet extends StatefulWidget {
  const _CoachNoteSheet({
    required this.title,
    required this.hint,
    required this.deleteLabel,
    this.initial,
  });

  final String title;
  final String hint;
  final String deleteLabel;
  final String? initial;

  @override
  State<_CoachNoteSheet> createState() => _CoachNoteSheetState();
}

class _CoachNoteSheetState extends State<_CoachNoteSheet> {
  late String _text = widget.initial ?? '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    return SheetForm(
      title: widget.title,
      footer: FilledButton(
        key: const ValueKey('coach_note_save'),
        onPressed: _text.trim().isEmpty
            ? null
            : () => navigator.pop(NoteKept(_text.trim())),
        child: Text(l10n.sheetSave),
      ),
      children: [
        DraftField(
          value: _text,
          hint: widget.hint,
          maxLines: 6,
          autofocus: true,
          onChanged: (text) => setState(() => _text = text),
        ),
        if (widget.initial != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const ValueKey('coach_note_delete'),
              style: TextButton.styleFrom(foregroundColor: context.c.rd),
              onPressed: () => navigator.pop(const NoteDeleted()),
              child: Text(widget.deleteLabel),
            ),
          ),
        ],
      ],
    );
  }
}

/// Runs [change] against the server, then loads the client again; tells
/// the coach when it did not reach the server.
Future<void> _apply(
  BuildContext context,
  WidgetRef ref,
  ClientQuery query,
  Future<void> Function() change,
) async {
  final notices = Notices.of(context);
  final failed = AppLocalizations.of(context).coachSaveFailed;
  try {
    await change();
  } on Object {
    notices.show(failed);
    return;
  }
  ref
    ..invalidate(clientDetailProvider(query))
    ..invalidate(clientMonthProvider)
    ..invalidate(coachOverviewProvider);
}

/// Writes, changes or deletes the coach's note for [day] of a client.
Future<void> editDayNote(
  BuildContext context,
  WidgetRef ref, {
  required ClientQuery query,
  required String clientName,
  required CalendarDay day,
  required CalendarDay today,
  DayNote? note,
}) async {
  final l10n = AppLocalizations.of(context);
  final api = ref.read(coachClientsApiProvider);
  final edit = await showCoachNoteSheet(
    context,
    title: l10n.dayNoteEditorTitle(dayLabel(l10n, day, today)),
    hint: l10n.dayNoteEditorHint(clientName),
    deleteLabel: l10n.dayNoteDelete,
    initial: note?.body,
  );
  if (edit == null || api == null || !context.mounted) return;
  await _apply(context, ref, query, () async {
    switch (edit) {
      case NoteKept(:final text):
        await api.writeDayNote(
          query.clientId,
          id: note?.id ?? const Uuid().v4(),
          day: day,
          body: text,
          plannedSessionId: note?.plannedSessionId,
        );
      case NoteDeleted():
        await api.deleteDayNote(query.clientId, note!.id);
    }
  });
}

/// Adds, changes or deletes one of the coach's private notes on a client.
Future<void> editPrivateNote(
  BuildContext context,
  WidgetRef ref, {
  required ClientQuery query,
  PrivateNote? note,
}) async {
  final l10n = AppLocalizations.of(context);
  final api = ref.read(coachClientsApiProvider);
  final edit = await showCoachNoteSheet(
    context,
    title: l10n.privateNoteEditorTitle,
    hint: l10n.privateNoteEditorHint,
    deleteLabel: l10n.privateNoteDelete,
    initial: note?.body,
  );
  if (edit == null || api == null || !context.mounted) return;
  await _apply(context, ref, query, () async {
    switch (edit) {
      case NoteKept(:final text) when note == null:
        await api.addPrivateNote(query.clientId, text);
      case NoteKept(:final text):
        await api.changePrivateNote(query.clientId, note!.id, text);
      case NoteDeleted():
        await api.deletePrivateNote(query.clientId, note!.id);
    }
  });
}
