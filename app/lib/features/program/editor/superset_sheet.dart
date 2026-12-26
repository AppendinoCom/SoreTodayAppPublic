import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/model/planned_set.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/plan/edit/slot_edit.dart';
import '../../../domain/plan/edit/superset_edit.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'cardio_target_fields.dart';
import 'editor_parts.dart';
import 'percent_fields.dart';
import 'set_rows.dart';
import '../../common/effort_shown.dart';

/// Opens the sets of a whole superset in one place, round by round as
/// the workout runs them: in each round one set of every exercise, then
/// the rest. The number of rounds and the rest after a round belong to
/// the superset; reps and effort to each exercise's set of the round;
/// warm-ups to each exercise. Every change goes to [onChanged] at once.
Future<void> showSupersetSheet(
  BuildContext context, {
  required List<Slot> members,
  required String Function(Slot slot) nameOf,
  required ValueChanged<List<Slot>> onChanged,
  bool? showsEffort,
}) => showEditorSheet<void>(
  context,
  (context) => _withEffort(
    showsEffort,
    _SupersetSheet(members: members, nameOf: nameOf, onChanged: onChanged),
  ),
);

/// [child] where effort shows as [showsEffort] says (`null`: by the
/// setting).
Widget _withEffort(bool? showsEffort, Widget child) => showsEffort == null
    ? child
    : EffortShown(isShown: showsEffort, child: child);

class _SupersetSheet extends StatefulWidget {
  const _SupersetSheet({
    required this.members,
    required this.nameOf,
    required this.onChanged,
  });

  final List<Slot> members;
  final String Function(Slot slot) nameOf;
  final ValueChanged<List<Slot>> onChanged;

  @override
  State<_SupersetSheet> createState() => _SupersetSheetState();
}

class _SupersetSheetState extends State<_SupersetSheet> {
  late var _members = widget.members;

  /// The exercises whose load goes by the one-rep max. The percentage is
  /// asked for in the sheet of the exercise itself.
  late final _byPercent = {
    for (final slot in widget.members)
      if (slot.usesPercent) slot.id,
  };

  void _set(List<Slot> members) {
    setState(() => _members = members);
    widget.onChanged(members);
  }

  void _setOne(Slot slot) =>
      _set([for (final s in _members) s.id == slot.id ? slot : s]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final rounds = supersetRoundCount(_members);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text, style: AppText.section.copyWith(color: c.tx)),
    );
    return SheetForm(
      title: l10n.supersetGroupLabel,
      subtitle: l10n.editSupersetHelp,
      footer: FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(l10n.editDone),
      ),
      children: [
        _LabelledRow(
          label: l10n.editRounds,
          child: CountStepper(
            key: const Key('superset_rounds'),
            value: rounds,
            min: 1,
            max: 12,
            semanticLabel: l10n.editRounds,
            onChanged: (count) => _set(setRoundCount(_members, count)),
          ),
        ),
        const SizedBox(height: 8),
        _LabelledRow(
          label: l10n.editRoundRest,
          child: RestPill(
            key: const Key('superset_rest'),
            seconds: supersetRoundRest(_members),
            onChanged: (rest) => _set(setRoundRest(_members, rest)),
          ),
        ),
        heading(l10n.editWarmups),
        for (final slot in _members)
          _LabelledRow(
            label: widget.nameOf(slot),
            child: CountStepper(
              value: SlotSets.of(slot).warmups.length,
              max: 8,
              semanticLabel: '${l10n.editWarmups} ${widget.nameOf(slot)}',
              onChanged: (count) => _setOne(setWarmupCount(slot, count)),
            ),
          ),
        for (var round = 0; round < rounds; round++)
          _Round(
            key: ValueKey('superset_round_$round'),
            number: round + 1,
            members: _members,
            nameOf: widget.nameOf,
            byPercent: _byPercent,
            onChanged: _setOne,
            onRemove: rounds > 1
                ? () => _set(removeRound(_members, round))
                : null,
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('superset_add_round'),
            onPressed: () => _set(setRoundCount(_members, rounds + 1)),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(l10n.editAddRound),
          ),
        ),
      ],
    );
  }
}

/// A label on the left, its control on the right.
class _LabelledRow extends StatelessWidget {
  const _LabelledRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyLg.copyWith(color: context.c.tx),
          ),
        ),
        child,
      ],
    ),
  );
}

/// One round: the set of every exercise that has one in it, in order.
class _Round extends StatelessWidget {
  const _Round({
    required this.number,
    required this.members,
    required this.nameOf,
    required this.byPercent,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int number;
  final List<Slot> members;
  final String Function(Slot slot) nameOf;
  final Set<String> byPercent;
  final ValueChanged<Slot> onChanged;

  /// `null` for the only round left, which stays.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final index = number - 1;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.editRoundNumber(number),
                  style: AppText.section.copyWith(color: c.tx),
                ),
              ),
              IconButton(
                tooltip: l10n.editRemoveRound,
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 18),
                color: c.mu,
                disabledColor: c.li.withValues(alpha: 0.4),
              ),
            ],
          ),
          for (final slot in members)
            if (SlotSets.of(slot).working.length > index)
              _RoundSet(
                name: nameOf(slot),
                set: SlotSets.of(slot).working[index],
                mode: slot.inputMode,
                percentOf: byPercent.contains(slot.id) ? slot : null,
                onChanged: (set) =>
                    onChanged(updateWorkingSet(slot, index, set)),
              ),
        ],
      ),
    );
  }
}

/// The set of one exercise in a round: its target and its effort. The
/// rest is the round's.
class _RoundSet extends StatelessWidget {
  const _RoundSet({
    required this.name,
    required this.set,
    required this.mode,
    required this.onChanged,
    this.percentOf,
  });

  final String name;
  final PlannedSet set;
  final SetInputMode mode;
  final ValueChanged<PlannedSet> onChanged;

  /// The slot whose load goes by the one-rep max, if it does.
  final Slot? percentOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final rir = RirPill(
      value: set.rir,
      onChanged: (rir) => onChanged(withRir(set, rir)),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ),
                if (percentOf case final slot?)
                  PercentWeight(slot: slot, percent: set.percent),
              ],
            ),
          ),
          if (mode == SetInputMode.distance) ...[
            CardioTargetFields(set: set, onChanged: onChanged),
            Align(alignment: AlignmentDirectional.centerStart, child: rir),
          ] else
            Row(
              children: [
                Expanded(
                  child: DraftField(
                    value: set.reps?.label ?? '',
                    hint: targetHint(l10n, mode),
                    capitalization: TextCapitalization.none,
                    onChanged: (text) => onChanged(withReps(set, text)),
                  ),
                ),
                if (percentOf != null) ...[
                  const SizedBox(width: 6),
                  Expanded(
                    child: PercentField(
                      percent: set.percent,
                      onChanged: (percent) =>
                          onChanged(withPercent(set, percent)),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                rir,
              ],
            ),
        ],
      ),
    );
  }
}
