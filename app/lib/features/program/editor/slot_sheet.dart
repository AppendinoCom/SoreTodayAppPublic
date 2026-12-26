import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/choices/choice_edit.dart';
import '../../../domain/model/planned_set.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/plan/edit/slot_edit.dart';
import '../../../domain/progression/progression_rule.dart';
import '../../../domain/progression/rule_of.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/choices/choice_scale_editor.dart';
import '../../common/formatting.dart';
import '../../common/rule_names.dart';
import '../../cardio/cardio.dart';
import '../../common/stats/stats_widgets.dart';
import 'editor_parts.dart';
import 'percent_fields.dart';
import 'progression_picker.dart';
import 'set_rows.dart';
import '../../common/effort_shown.dart';

/// Opens the sets of one exercise of a day: warm-ups, working sets with
/// their target, effort and rest, intensity sets and the notes. Every
/// change goes to [onChanged] at once; the day it belongs to is saved or
/// thrown away as a whole.
///
/// [routineRule] is the progression rule of the routine (or program day,
/// [isProgramDay]) the exercise belongs to; the exercise may follow it or
/// a rule of its own.
///
/// [showsEffort] says whether effort targets show (`null`: as the app's
/// setting says). [isLive] edits an exercise of a workout in progress:
/// how its sets are measured stays as the workout logs them.
Future<void> showSlotSheet(
  BuildContext context, {
  required Slot slot,
  required String exerciseName,
  required ValueChanged<Slot> onChanged,
  ProgressionRule? routineRule,
  bool isProgramDay = false,
  bool? showsEffort,
  bool isLive = false,
}) => showEditorSheet<void>(context, (context) {
  final sheet = _SlotSheet(
    slot: slot,
    exerciseName: exerciseName,
    onChanged: onChanged,
    routineRule: routineRule,
    isProgramDay: isProgramDay,
    isLive: isLive,
  );
  return showsEffort == null
      ? sheet
      : EffortShown(isShown: showsEffort, child: sheet);
});

class _SlotSheet extends StatefulWidget {
  const _SlotSheet({
    required this.slot,
    required this.exerciseName,
    required this.onChanged,
    required this.routineRule,
    required this.isProgramDay,
    required this.isLive,
  });

  final Slot slot;
  final String exerciseName;
  final ValueChanged<Slot> onChanged;
  final ProgressionRule? routineRule;
  final bool isProgramDay;
  final bool isLive;

  @override
  State<_SlotSheet> createState() => _SlotSheetState();
}

class _SlotSheetState extends State<_SlotSheet> {
  late Slot _slot = widget.slot;

  /// The kinds of set the sheet has a percentage field for: those that had
  /// one when it opened, and working sets once the lifter asks. A field
  /// stays while it is empty.
  late final _percentKinds = {
    for (final set in widget.slot.sets)
      if (set.percent != null) set.type,
  };

  void _set(Slot slot) {
    setState(() => _slot = slot);
    widget.onChanged(slot);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final sets = SlotSets.of(_slot);
    final mode = _slot.inputMode;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(text, style: AppText.section.copyWith(color: c.tx)),
    );
    return SheetForm(
      title: widget.exerciseName,
      footer: FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(l10n.editDone),
      ),
      children: [
        if (!widget.isLive) ...[
          FieldLabel(l10n.exFieldMeasure),
          SegmentedPicker<SetInputMode>(
            values: const [
              SetInputMode.numeric,
              SetInputMode.time,
              SetInputMode.text,
              SetInputMode.distance,
              SetInputMode.choice,
            ],
            selected: mode,
            onChanged: (mode) => _set(withInputMode(_slot, mode)),
            labelOf: (mode) => switch (mode) {
              // Five segments: the short name fits where "Weight × reps"
              // does not.
              SetInputMode.numeric => l10n.inputWeight,
              SetInputMode.time => l10n.exMeasureTime,
              SetInputMode.text => l10n.exMeasureText,
              SetInputMode.distance => l10n.inputCardio,
              SetInputMode.choice => l10n.exMeasureChoice,
            },
            height: 40,
          ),
        ],
        if (mode == SetInputMode.choice && !widget.isLive) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
            child: Text(
              l10n.exMeasureChoiceHelp,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
          ChoiceScaleEditor(
            scale: _slot.choiceScale,
            onChanged: (scale) => _set(withChoices(_slot, scale)),
          ),
        ],
        if (mode != SetInputMode.text &&
            mode != SetInputMode.distance &&
            mode != SetInputMode.choice) ...[
          const SizedBox(height: 12),
          _SlotRuleTile(
            slot: _slot,
            routineRule: widget.routineRule,
            isProgramDay: widget.isProgramDay,
            onChanged: _set,
          ),
        ],
        if (mode == SetInputMode.distance) ...[
          heading(l10n.builderEditTitle),
          SlotSessionBuilder(
            key: ValueKey(_slot.id),
            slot: _slot,
            onChanged: _set,
          ),
        ] else
          ..._setSections(l10n, sets, mode, heading),
        heading(l10n.editNotes),
        DraftField(
          label: l10n.editRestNote,
          value: _slot.restNote ?? '',
          hint: l10n.editRestNoteHint,
          capitalization: TextCapitalization.none,
          onChanged: (text) => _set(withRestNote(_slot, text)),
        ),
        const SizedBox(height: 12),
        DraftField(
          label: l10n.editSlotNote,
          value: _slot.note ?? '',
          hint: l10n.editSlotNoteHint,
          maxLines: 5,
          onChanged: (text) => _set(withNote(_slot, text)),
        ),
      ],
    );
  }

  List<Widget> _setSections(
    AppLocalizations l10n,
    SlotSets sets,
    SetInputMode mode,
    Widget Function(String) heading,
  ) {
    final c = context.c;
    final isWeight = mode == SetInputMode.numeric;
    final showsPercent = isWeight && _percentKinds.contains(SetType.working);
    return [
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: Text(
              l10n.editWarmups,
              style: AppText.bodyLg.copyWith(color: c.tx),
            ),
          ),
          CountStepper(
            value: sets.warmups.length,
            max: 8,
            semanticLabel: l10n.editWarmups,
            onChanged: (count) => _set(setWarmupCount(_slot, count)),
          ),
        ],
      ),
      if (isWeight && _percentKinds.contains(SetType.warmup))
        for (final (index, set) in sets.warmups.indexed)
          WarmupPercentRow(
            number: index + 1,
            slot: _slot,
            set: set,
            onChanged: (set) => _set(updateWarmup(_slot, index, set)),
          ),
      heading(l10n.workingSets),
      if (isWeight && _percentKinds.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PercentMaxTile(slot: _slot, onChanged: _set),
        ),
      if (sets.working.length > 1) _AllSets(slot: _slot, onChanged: _set),
      for (final (index, set) in sets.working.indexed)
        WorkingSetRow(
          number: index + 1,
          set: set,
          mode: mode,
          percentOf: showsPercent ? _slot : null,
          onChanged: (set) => _set(updateWorkingSet(_slot, index, set)),
          onRemove: sets.working.length > 1
              ? () => _set(removeWorkingSet(_slot, index))
              : null,
        ),
      Wrap(
        children: [
          TextButton.icon(
            onPressed: () => _set(addWorkingSet(_slot)),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(l10n.editAddSet),
          ),
          if (isWeight && !showsPercent)
            TextButton.icon(
              onPressed: () =>
                  setState(() => _percentKinds.add(SetType.working)),
              icon: const Icon(Icons.percent_rounded, size: 18),
              label: Text(l10n.editPercentAdd),
            ),
        ],
      ),
      heading(l10n.intensitySets),
      if (sets.intensity.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            l10n.editIntensityHint,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        ),
      for (final (index, set) in sets.intensity.indexed)
        IntensitySetCard(
          set: set,
          mode: mode,
          showsPercent: isWeight && _percentKinds.contains(set.type),
          onChanged: (set) => _set(updateIntensitySet(_slot, index, set)),
          onRemove: () => _set(removeIntensitySet(_slot, index)),
        ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final type in intensitySetTypes)
            FilterPill(
              label: setTypeName(l10n, type),
              icon: Icons.add_rounded,
              isSelected: false,
              onTap: () => _set(addIntensitySet(_slot, type)),
            ),
        ],
      ),
    ];
  }
}

/// The effort and the rest of all working sets at once. With no effort
/// chosen here the whole exercise has no RIR target.
class _AllSets extends StatelessWidget {
  const _AllSets({required this.slot, required this.onChanged});

  final Slot slot;
  final ValueChanged<Slot> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final working = SlotSets.of(slot).working;
    final rirs = {for (final PlannedSet set in working) set.rir};
    final rests = {for (final PlannedSet set in working) set.restSeconds};
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.editAllSets,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ),
          RirPill(
            value: rirs.length == 1 ? rirs.single : null,
            isMixed: rirs.length > 1,
            onChanged: (rir) => onChanged(setRirOfAll(slot, rir)),
          ),
          const SizedBox(width: 6),
          RestPill(
            seconds: rests.length == 1 ? rests.single : null,
            isMixed: rests.length > 1,
            onChanged: (rest) => onChanged(setRestOfAll(slot, rest)),
          ),
          const SizedBox(width: 36),
        ],
      ),
    );
  }
}

/// The progression rule of the exercise: its own, or the one of its
/// routine (day).
class _SlotRuleTile extends StatelessWidget {
  const _SlotRuleTile({
    required this.slot,
    required this.routineRule,
    required this.isProgramDay,
    required this.onChanged,
  });

  final Slot slot;
  final ProgressionRule? routineRule;
  final bool isProgramDay;
  final ValueChanged<Slot> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final inherited = ruleName(
      l10n,
      inheritedRuleOf(slot, routine: routineRule),
    );
    final inheritTitle = isProgramDay
        ? l10n.ruleInheritDay(inherited)
        : l10n.ruleInheritRoutine(inherited);
    final own = slot.progression;
    final choices = rulesForMode(slot.inputMode);
    return ProgressionTile(
      title: own == null ? inheritTitle : ruleName(l10n, own),
      help: own == null ? l10n.ruleInheritHelp : ruleHelp(l10n, own),
      onTap: () async {
        final choice = await showRuleSheet(
          context,
          choices: choices,
          selected: own != null && choices.contains(own) ? own : null,
          inheritTitle: inheritTitle,
        );
        if (choice != null) onChanged(withRule(slot, choice.rule));
      },
    );
  }
}
