import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/plan/edit/program_edit.dart';
import '../../../domain/tips/deload_week.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/week_kind_widgets.dart';
import 'edit_session.dart';
import 'editor_parts.dart';

/// What the lifter asked for when leaving the sheet of a week.
enum WeekAction { duplicate, remove }

/// Opens one week of the draft: the name of its block, its note and what
/// it is for (normal, intro, deload) are edited in place; a copy or the removal of the week comes back as the
/// action to carry out.
Future<WeekAction?> showWeekSheet(
  BuildContext context, {
  required String programId,
  required int week,
}) => showEditorSheet<WeekAction>(
  context,
  (context) => _WeekSheet(programId: programId, week: week),
);

class _WeekSheet extends ConsumerStatefulWidget {
  const _WeekSheet({required this.programId, required this.week});

  final String programId;
  final int week;

  @override
  ConsumerState<_WeekSheet> createState() => _WeekSheetState();
}

class _WeekSheetState extends ConsumerState<_WeekSheet> {
  /// The weeks of the block as the sheet opened: a name typed half-way
  /// may match another block's and must not pull that one in.
  late final Set<int> _block = weeksOfBlock(
    ref.read(editSessionProvider(widget.programId)).requireValue.program,
    widget.week,
  );
  late bool _wholeBlock = _block.length > 1;

  /// The block's name goes to the whole block when asked; a note belongs
  /// to its week alone.
  void _describe({String? label, String? note}) =>
      ref.read(editSessionProvider(widget.programId).notifier).edit((program) {
        final own = {widget.week};
        var edited = program;
        if (label != null) {
          edited = describeWeeks(
            edited,
            _wholeBlock ? _block : own,
            label: label,
          );
        }
        if (note != null) {
          final current = edited.weeks[widget.week - 1].label ?? '';
          edited = describeWeeks(edited, own, label: current, note: note);
        }
        return edited;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final session = ref.watch(editSessionProvider(widget.programId)).value;
    final number = widget.week;
    if (session == null || number > session.program.weeks.length) {
      return const SizedBox.shrink();
    }
    final week = session.program.weeks[number - 1];
    final canRemove = session.canRemoveWeek(number);
    final canDuplicate = session.canDuplicateWeek(number);
    return SheetForm(
      title: l10n.weekTitle(number),
      footer: FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(l10n.editDone),
      ),
      children: [
        DraftField(
          label: l10n.editBlockName,
          value: week.label ?? '',
          hint: l10n.editBlockNameHint,
          onChanged: (text) => _describe(label: text),
        ),
        if (_block.length > 1)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.editWholeBlock(_block.first, _block.last),
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
            value: _wholeBlock,
            onChanged: (on) => setState(() => _wholeBlock = on),
          )
        else
          const SizedBox(height: 14),
        DraftField(
          label: l10n.editWeekNote,
          value: week.note ?? '',
          hint: l10n.editWeekNoteHint,
          maxLines: 5,
          onChanged: (text) => _describe(note: text),
        ),
        const SizedBox(height: 16),
        WeekKindPicker(
          selected: week.kind,
          hint: looksLikeDeload(session.program, number)
              ? l10n.weekKindLooksLighter
              : null,
          onChanged: (kind) => ref
              .read(editSessionProvider(widget.programId).notifier)
              .edit((program) => withWeekKind(program, number, kind)),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: canDuplicate
                    ? () => Navigator.of(context).pop(WeekAction.duplicate)
                    : null,
                child: Text(l10n.editDuplicate),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: canRemove
                    ? () => Navigator.of(context).pop(WeekAction.remove)
                    : null,
                style: OutlinedButton.styleFrom(foregroundColor: c.rd),
                child: Text(l10n.editRemoveWeek),
              ),
            ),
          ],
        ),
        if (!canRemove || !canDuplicate)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              l10n.editWeekLocked,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
      ],
    );
  }
}

/// Asks how many weeks a plain set of days should become. Gives back the
/// count, or `null` when the sheet was left.
Future<int?> showAddWeeksSheet(BuildContext context) =>
    showEditorSheet<int>(context, (context) => const _AddWeeksSheet());

class _AddWeeksSheet extends StatefulWidget {
  const _AddWeeksSheet();

  @override
  State<_AddWeeksSheet> createState() => _AddWeeksSheetState();
}

class _AddWeeksSheetState extends State<_AddWeeksSheet> {
  var _count = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SheetForm(
      title: l10n.editPlanByWeeks,
      subtitle: l10n.editPlanByWeeksBody,
      footer: FilledButton(
        onPressed: () => Navigator.of(context).pop(_count),
        child: Text(l10n.editAddWeeks),
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.editWeeksCount,
                style: AppText.bodyLg.copyWith(color: c.tx),
              ),
            ),
            CountStepper(
              value: _count,
              min: 2,
              max: 52,
              semanticLabel: l10n.editWeeksCount,
              onChanged: (count) => setState(() => _count = count),
            ),
          ],
        ),
      ],
    );
  }
}
