import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/program.dart';
import '../../../domain/plan/edit/program_parts.dart';
import '../../../domain/plan/update/program_changes.dart';
import '../../../domain/plan/update/program_update.dart';
import '../../../domain/plan/update/update_selection.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/effort_text.dart';
import '../editor/editor_parts.dart';
import 'program_update_rows.dart';

/// What the lifter chose on the sheet of an update.
enum ProgramUpdateChoice {
  update,

  /// Stay with the copy as it is and stop offering this version.
  keep,
}

/// How the lifter left the sheet, and what of the update they take.
typedef ProgramUpdateAnswer = ({
  ProgramUpdateChoice choice,
  UpdateSelection selection,
});

/// What a newer version changes in the lifter's copy of a program, by
/// exercise, and what stays. Where the two can be combined, each exercise
/// has a tick to take its changes or to leave it. Pops with a
/// [ProgramUpdateAnswer].
class ProgramUpdateSheet extends ConsumerStatefulWidget {
  const ProgramUpdateSheet({
    required this.copy,
    required this.update,
    super.key,
  });

  /// The lifter's copy as it is now.
  final Program copy;
  final ProgramUpdate update;

  @override
  ConsumerState<ProgramUpdateSheet> createState() => _ProgramUpdateSheetState();
}

class _ProgramUpdateSheetState extends ConsumerState<ProgramUpdateSheet> {
  /// The slots whose changes the lifter does not take.
  final _left = <String>{};

  /// The slots the new version lacks that go.
  final _removed = <String>{};

  ProgramUpdate get _update => widget.update;

  void _answer(ProgramUpdateChoice choice) {
    final ProgramUpdateAnswer answer = (
      choice: choice,
      selection: UpdateSelection(left: _left, removed: _removed),
    );
    Navigator.of(context).pop(answer);
  }

  static void _put(Set<String> set, String slotId, {required bool isIn}) =>
      isIn ? set.add(slotId) : set.remove(slotId);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final copy = widget.copy;
    final from = copy.version, to = _update.original.version!;
    return SheetForm(
      title: l10n.puTitle(copy.name),
      subtitle: from == null ? l10n.puVersionTo(to) : l10n.puVersions(from, to),
      footer: _Footer(_update.kind, onChosen: _answer),
      children: [
        _Stays(_update.kind),
        if (_update.own.isNotEmpty) ..._own(l10n),
        const SizedBox(height: 20),
        ..._changes(l10n),
      ],
    );
  }

  /// The exercises the new version lacks, each with a tick to keep it.
  List<Widget> _own(AppLocalizations l10n) => [
    const SizedBox(height: 20),
    UpdateSection(title: l10n.puOwn, hint: l10n.puOwnHint),
    for (final own in _update.own)
      OwnExerciseRow(
        own,
        key: ValueKey('update_keep.${own.slotId}'),
        weekCount: weekCountOf(widget.copy),
        isOn: !_removed.contains(own.slotId),
        onChanged: (stays) =>
            setState(() => _put(_removed, own.slotId, isIn: !stays)),
      ),
  ];

  /// What the new version changes, by day and exercise.
  List<Widget> _changes(AppLocalizations l10n) {
    final c = context.c;
    final weeksBefore = weekCountOf(widget.copy);
    final weeks = weekCountOf(_update.program);
    final aside = _aside(l10n), days = _byDay();
    final scale = ref.watch(effortScaleProvider);
    final slots = {for (final day in days.values) ...day.keys};
    final canChoose = _update.canChoose && slots.isNotEmpty;
    return [
      UpdateSection(
        title: l10n.puChanges,
        hint: canChoose ? l10n.puChangesHint : null,
        isAllOn: _left.isEmpty,
        onAll: canChoose
            ? (on) => setState(() {
                _left.clear();
                if (!on) _left.addAll(slots);
              })
            : null,
      ),
      if (_update.changes.isEmpty && aside.isEmpty && weeksBefore == weeks)
        Text(l10n.puNoChanges, style: AppText.bodySm.copyWith(color: c.mu)),
      if (weeksBefore != weeks)
        Text(
          l10n.puFromTo(l10n.puWeekCount, '$weeksBefore', '$weeks'),
          style: AppText.bodySm.copyWith(color: c.tx),
        ),
      for (final MapEntry(key: day, value: exercises) in days.entries) ...[
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            l10n.plan(day),
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        ),
        for (final MapEntry(key: slotId, value: changes) in exercises.entries)
          ExerciseChangesRow(
            changes,
            key: ValueKey('update_take.$slotId'),
            weekCount: weeks,
            scale: scale,
            isOn: !_left.contains(slotId),
            onChanged: canChoose
                ? (isTaken) =>
                      setState(() => _put(_left, slotId, isIn: !isTaken))
                : null,
          ),
      ],
      if (aside.isNotEmpty) const SizedBox(height: 4),
      for (final text in aside)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(text, style: AppText.bodySm.copyWith(color: c.mu)),
        ),
    ];
  }

  /// What is told once for all exercises: their notes, their videos and
  /// their names.
  List<String> _aside(AppLocalizations l10n) {
    final notes = {
      for (final change in _update.changes)
        if (change.field == PlanChangeField.note &&
            !_left.contains(change.slotId))
          change.slotId,
    };
    final videos = _update.exercises.where((each) => each.hasNewVideo).length;
    return [
      if (notes.isNotEmpty) l10n.puNotes(notes.length),
      if (videos > 0) l10n.puVideos(videos),
      for (final (:from, :to) in _update.renames) l10n.puRenamed(from, to),
    ];
  }

  /// The changes by day and exercise, without those of a note: they are
  /// told once for all of them.
  Map<String, Map<String, List<PlanChange>>> _byDay() {
    final days = <String, Map<String, List<PlanChange>>>{};
    for (final change in _update.changes) {
      if (change.field == PlanChangeField.note) continue;
      final day = days[change.dayName] ??= {};
      (day[change.slotId] ??= []).add(change);
    }
    return days;
  }
}

/// What the update leaves alone, or that it does not.
class _Stays extends StatelessWidget {
  const _Stays(this.kind);

  final ProgramUpdateKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final losesEdits = kind == ProgramUpdateKind.losesEdits;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          losesEdits ? Icons.warning_amber_rounded : Icons.check_rounded,
          size: 20,
          color: losesEdits ? c.rd : c.gr,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(switch (kind) {
            ProgramUpdateKind.plain => l10n.puStays,
            ProgramUpdateKind.keepsEdits => l10n.puStaysEdited,
            ProgramUpdateKind.losesEdits => l10n.puLosesEdits,
          }, style: AppText.bodySm.copyWith(color: c.tx)),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer(this.kind, {required this.onChosen});

  final ProgramUpdateKind kind;
  final ValueChanged<ProgramUpdateChoice> onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final update = FilledButton(
      onPressed: () => onChosen(ProgramUpdateChoice.update),
      child: Text(l10n.puUpdate),
    );
    if (kind != ProgramUpdateKind.losesEdits) return update;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: () => onChosen(ProgramUpdateChoice.keep),
          child: Text(l10n.puKeep),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => onChosen(ProgramUpdateChoice.update),
          style: OutlinedButton.styleFrom(foregroundColor: context.c.rd),
          child: Text(l10n.puReplace),
        ),
      ],
    );
  }
}
