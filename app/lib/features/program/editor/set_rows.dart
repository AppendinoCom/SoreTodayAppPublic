import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/planned_set.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/plan/edit/slot_edit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/effort_text.dart';
import '../../common/formatting.dart';
import '../../common/option_sheet.dart';
import '../plan_text.dart';
import 'cardio_target_fields.dart';
import 'editor_parts.dart';
import 'percent_fields.dart';
import '../../common/effort_shown.dart';

/// The effort targets offered; anything else a plan carries is kept and
/// shown next to them.
const _rirChoices = <num>[0, 1, 2, 3, 4, 5];
const _restChoices = [30, 45, 60, 90, 120, 150, 180, 240, 300];

/// A value that opens a sheet of choices: the effort target, the rest.
class _MenuPill<T> extends StatelessWidget {
  const _MenuPill({
    required this.label,
    required this.tooltip,
    required this.choices,
    required this.onSelected,
    this.selected,
    this.isSet = true,
    this.icon,
  });

  final String label;
  final String tooltip;
  final List<(T, String)> choices;
  final ValueChanged<T> onSelected;

  /// The choice ticked in the sheet; `null` while the sets disagree.
  final T? selected;

  /// Greyed while there is no value behind the label.
  final bool isSet;
  final IconData? icon;

  Future<void> _open(BuildContext context) async {
    final current = selected;
    final picked = await showOptionSheet<T>(
      context,
      title: tooltip,
      groups: [
        SheetOptionGroup([
          for (final (value, text) in choices) SheetOption(value, text),
        ]),
      ],
      selected: {?current},
    );
    final value = picked?.firstOrNull;
    if (value != null) onSelected(value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = isSet ? c.tx : c.mu;
    final radius = BorderRadius.circular(AppRadii.field);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.seg,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => _open(context),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: c.mu),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: AppText.secondary.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(Icons.arrow_drop_down_rounded, size: 18, color: c.li),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The effort target of a set, or of all sets at once, on the lifter's
/// effort scale (the value stays RIR). Leaving it out is a choice like any
/// other: a set does not need a RIR.
class RirPill extends ConsumerWidget {
  const RirPill({
    required this.value,
    required this.onChanged,
    this.isMixed = false,
    super.key,
  });

  final num? value;
  final ValueChanged<num?> onChanged;

  /// The sets behind the pill do not agree.
  final bool isMixed;

  // A sheet cannot hand out `null`, so "none" travels as -1.
  static const num _none = -1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Where effort is not tracked there is no target to set; one already
    // set stays in the plan, unshown.
    if (!effortShown(context, ref)) return const SizedBox.shrink();
    final scale = ref.watch(effortScaleProvider);
    final isRpe = scale == EffortScale.rpe;
    final current = value;
    return _MenuPill<num>(
      tooltip: isRpe ? l10n.editRpeTooltip : l10n.editRirTooltip,
      isSet: current != null || isMixed,
      selected: isMixed ? null : (current ?? _none),
      label: isMixed
          ? effortText(l10n, scale, '…')
          : (current == null
                ? (isRpe ? l10n.editRpeNone : l10n.editRirNone)
                : effortLabel(l10n, scale, current)),
      choices: [
        (_none, isRpe ? l10n.editRpeNoneLong : l10n.editRirNoneLong),
        for (final rir in {..._rirChoices, ?current}.toList()..sort())
          (
            rir,
            rir == 0
                ? (isRpe ? l10n.editRpeFailure : l10n.editRirFailure)
                : effortLabel(l10n, scale, rir),
          ),
      ],
      onSelected: (rir) => onChanged(rir == _none ? null : rir),
    );
  }
}

/// The rest after a set, or after all sets at once.
class RestPill extends StatelessWidget {
  const RestPill({
    required this.seconds,
    required this.onChanged,
    this.isMixed = false,
    super.key,
  });

  final int? seconds;
  final ValueChanged<int?> onChanged;
  final bool isMixed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = seconds;
    return _MenuPill<int>(
      tooltip: l10n.editRestTooltip,
      icon: Icons.timer_outlined,
      isSet: current != null || isMixed,
      selected: isMixed ? null : (current ?? 0),
      label: isMixed
          ? '…'
          : (current == null ? '–' : formatRest(l10n, current)),
      choices: [
        (0, l10n.editRestNone),
        for (final rest in {..._restChoices, ?current}.toList()..sort())
          (rest, formatRest(l10n, rest)),
      ],
      onSelected: (rest) => onChanged(rest == 0 ? null : rest),
    );
  }
}

/// What to type as the target of a set, by how the exercise is measured.
String targetHint(AppLocalizations l10n, SetInputMode mode) => switch (mode) {
  SetInputMode.numeric || SetInputMode.choice => l10n.editRepsHint,
  SetInputMode.time => l10n.editTimeHint,
  SetInputMode.text => l10n.editTextHint,
  SetInputMode.distance => l10n.editCardioTimeHint,
};

/// One working set: its target, its effort and its rest. With
/// [percentOf], the slot whose load goes by the one-rep max, also the
/// percentage and what it comes to.
class WorkingSetRow extends StatelessWidget {
  const WorkingSetRow({
    required this.number,
    required this.set,
    required this.mode,
    required this.onChanged,
    this.onRemove,
    this.percentOf,
    super.key,
  });

  final int number;
  final PlannedSet set;
  final SetInputMode mode;
  final ValueChanged<PlannedSet> onChanged;

  /// `null` for the only set left, which stays.
  final VoidCallback? onRemove;
  final Slot? percentOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final tag = SetNumber('$number');
    final pills = [
      RirPill(value: set.rir, onChanged: (rir) => onChanged(withRir(set, rir))),
      const SizedBox(width: 6),
      RestPill(
        seconds: set.restSeconds,
        onChanged: (rest) => onChanged(withRest(set, rest)),
      ),
    ];
    final remove = IconButton(
      tooltip: l10n.editRemoveSet,
      onPressed: onRemove,
      icon: const Icon(Icons.close_rounded, size: 18),
      color: c.mu,
      disabledColor: c.li.withValues(alpha: 0.4),
      constraints: const BoxConstraints.tightFor(width: 36, height: 44),
      padding: EdgeInsets.zero,
    );
    if (mode == SetInputMode.distance) {
      // Time and distance need the width; effort and rest go under them.
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          children: [
            Row(
              children: [
                tag,
                const SizedBox(width: 8),
                Expanded(
                  child: CardioTargetFields(set: set, onChanged: onChanged),
                ),
                remove,
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 36, top: 6),
              child: Row(children: pills),
            ),
          ],
        ),
      );
    }
    final reps = Expanded(
      child: DraftField(
        value: set.reps?.label ?? '',
        hint: targetHint(l10n, mode),
        capitalization: TextCapitalization.none,
        onChanged: (text) => onChanged(withReps(set, text)),
      ),
    );
    if (percentOf case final slot?) {
      return PercentSetLines(
        slot: slot,
        set: set,
        onChanged: onChanged,
        leading: [tag, const SizedBox(width: 8), reps],
        trailing: remove,
        under: pills,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          tag,
          const SizedBox(width: 8),
          reps,
          const SizedBox(width: 6),
          ...pills,
          remove,
        ],
      ),
    );
  }
}

/// One intensity set with the fields its kind has: what a drop takes off,
/// how long a hold lasts, which part of the range a partial uses.
class IntensitySetCard extends StatelessWidget {
  const IntensitySetCard({
    required this.set,
    required this.mode,
    required this.onChanged,
    required this.onRemove,
    this.showsPercent = false,
    super.key,
  });

  final PlannedSet set;
  final SetInputMode mode;
  final ValueChanged<PlannedSet> onChanged;
  final VoidCallback onRemove;

  /// The set has a percentage of the one-rep max to change.
  final bool showsPercent;

  void _patch(String field, Object? value) =>
      onChanged(patchSet(set, {field: value}));

  void _text(String field, String text) =>
      _patch(field, text.trim().isEmpty ? null : text.trim());

  Widget _percent(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      FieldLabel(l10n.editPercentField),
      PercentField(
        percent: set.percent,
        onChanged: (percent) => onChanged(withPercent(set, percent)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final reps = DraftField(
      label: l10n.editFieldTarget,
      value: set.reps?.label ?? '',
      hint: targetHint(l10n, mode),
      capitalization: TextCapitalization.none,
      onChanged: (text) => onChanged(withReps(set, text)),
    );
    Widget words(String label, String field, String? value, String hint) =>
        DraftField(
          label: label,
          value: value ?? '',
          hint: hint,
          capitalization: TextCapitalization.none,
          onChanged: (text) => _text(field, text),
        );
    final fields = switch (set.type) {
      SetType.drop => [
        words(
          l10n.editFieldLoad,
          'weightChange',
          set.weightChange,
          l10n.editFieldLoadHint,
        ),
        reps,
      ],
      SetType.partial => [
        reps,
        words(l10n.editFieldRange, 'rom', set.rom, l10n.editFieldRangeHint),
      ],
      SetType.hold => [
        DraftField(
          label: l10n.editFieldSeconds,
          value: set.holdSeconds?.toString() ?? '',
          hint: '30',
          isNumber: true,
          onChanged: (text) => _patch('holdSeconds', int.tryParse(text)),
        ),
        words(
          l10n.editFieldPosition,
          'holdPosition',
          set.holdPosition,
          l10n.editFieldPositionHint,
        ),
      ],
      SetType.myoRep => [reps],
      _ => [
        reps,
        words(
          l10n.editFieldTechnique,
          'technique',
          set.technique,
          l10n.editFieldTechniqueHint,
        ),
      ],
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
      decoration: BoxDecoration(
        color: c.inputBg,
        borderRadius: BorderRadius.circular(AppRadii.option),
        border: Border.all(color: c.bd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  setTypeName(l10n, set.type),
                  style: AppText.cardTitleSm.copyWith(
                    color: c.pu,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              RirPill(value: set.rir, onChanged: (rir) => _patch('rir', rir)),
              IconButton(
                tooltip: l10n.editRemoveSet,
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 18),
                color: c.mu,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8, top: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, field) in [
                  ...fields,
                  if (showsPercent) _percent(l10n),
                ].indexed) ...[
                  if (index > 0) const SizedBox(width: 10),
                  Expanded(child: field),
                ],
              ],
            ),
          ),
          if (set.type == SetType.myoRep)
            // Not a list tile: its ink would hide behind the card's colour.
            Padding(
              padding: const EdgeInsets.only(right: 4, top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.editExtraSets,
                      style: AppText.bodySm.copyWith(color: c.tx),
                    ),
                  ),
                  Switch(
                    value: set.allowExtraSets ?? false,
                    onChanged: (on) =>
                        _patch('allowExtraSets', on ? true : null),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
