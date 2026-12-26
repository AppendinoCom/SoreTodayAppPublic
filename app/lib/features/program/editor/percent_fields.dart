import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/library/movement.dart';
import '../../../domain/model/planned_set.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/plan/edit/slot_edit.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/formatting.dart';
import '../../common/option_sheet.dart';
import '../../common/percent_text.dart';
import '../../common/unit_text.dart';
import '../plan_percent.dart';
import 'editor_parts.dart';
import 'progression_picker.dart';

/// The load of a set as a percentage of the one-rep max: `75`, `75-80`.
/// What is typed on the way to one (`75-`) stays in the field without
/// changing the set; leaving the field brings back what the set says.
class PercentField extends StatefulWidget {
  const PercentField({
    required this.percent,
    required this.onChanged,
    super.key,
  });

  final PercentTarget? percent;
  final ValueChanged<PercentTarget?> onChanged;

  @override
  State<PercentField> createState() => _PercentFieldState();
}

class _PercentFieldState extends State<PercentField> {
  late final _controller = TextEditingController(text: _label);
  final _focus = FocusNode();

  String get _label => widget.percent?.label ?? '';

  @override
  void initState() {
    super.initState();
    _focus.addListener(_left);
  }

  @override
  void didUpdateWidget(PercentField old) {
    super.didUpdateWidget(old);
    if (widget.percent != old.percent && _typed != widget.percent) {
      _controller.text = _label;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  PercentTarget? get _typed => PercentTarget.tryParse(_controller.text);

  void _left() {
    if (!_focus.hasFocus && _typed != widget.percent) _controller.text = _label;
  }

  void _changed(String text) {
    final percent = PercentTarget.tryParse(text);
    if (percent != null || text.trim().isEmpty) widget.onChanged(percent);
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focus,
    // A range needs the dash, which the number pad does not have.
    keyboardType: TextInputType.datetime,
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp('[0-9.,–-]')),
      LengthLimitingTextInputFormatter(11),
    ],
    onChanged: _changed,
    decoration: InputDecoration(
      hintText: AppLocalizations.of(context).editPercentHint,
      suffixText: '%',
      isDense: true,
    ),
  );
}

/// What the percentage of a set comes to: `90 kg`; empty while the
/// maximum is not known.
class PercentWeight extends ConsumerWidget {
  const PercentWeight({required this.slot, required this.percent, super.key});

  final Slot slot;
  final PercentTarget? percent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = percent;
    final load = watchPercentLoad(ref, slot);
    if (target == null || load == null) return const SizedBox.shrink();
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    return Text(
      percentWeight(
        AppLocalizations.of(context),
        target,
        load,
        prefs.weightUnit,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.secondary.copyWith(
        color: context.c.tx,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// A set whose load goes by the one-rep max of [slot], on two lines: its
/// fields with the percentage, and what that comes to next to [under].
class PercentSetLines extends StatelessWidget {
  const PercentSetLines({
    required this.slot,
    required this.set,
    required this.onChanged,
    required this.leading,
    required this.trailing,
    required this.under,
    super.key,
  });

  final Slot slot;
  final PlannedSet set;
  final ValueChanged<PlannedSet> onChanged;

  /// What comes before the percentage: the number and the target.
  final List<Widget> leading;
  final Widget trailing;
  final List<Widget> under;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: [
        Row(
          children: [
            ...leading,
            const SizedBox(width: 6),
            Expanded(
              child: PercentField(
                percent: set.percent,
                onChanged: (percent) => onChanged(withPercent(set, percent)),
              ),
            ),
            trailing,
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 38, right: 36, top: 6),
          child: Row(
            children: [
              Expanded(
                child: PercentWeight(slot: slot, percent: set.percent),
              ),
              ...under,
            ],
          ),
        ),
      ],
    ),
  );
}

/// One warm-up planned as a percentage: what it asks for, the percentage
/// to change, and what it comes to.
class WarmupPercentRow extends StatelessWidget {
  const WarmupPercentRow({
    required this.number,
    required this.slot,
    required this.set,
    required this.onChanged,
    super.key,
  });

  final int number;
  final Slot slot;
  final PlannedSet set;
  final ValueChanged<PlannedSet> onChanged;

  @override
  Widget build(BuildContext context) {
    final reps = set.reps?.label;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          SetNumber('W$number'),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              reps == null ? '' : '× $reps',
              style: AppText.bodySm.copyWith(color: context.c.mu),
            ),
          ),
          PercentWeight(slot: slot, percent: set.percent),
          const SizedBox(width: 10),
          SizedBox(
            width: 104,
            child: PercentField(
              percent: set.percent,
              onChanged: (percent) => onChanged(withPercent(set, percent)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Whose one-rep max the percentages of a slot count from, and what it is
/// by the log. A tap chooses another exercise.
class PercentMaxTile extends ConsumerWidget {
  const PercentMaxTile({
    required this.slot,
    required this.onChanged,
    super.key,
  });

  final Slot slot;
  final ValueChanged<Slot> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    String nameOf(String id) => exercises[id]?.name ?? l10n.unknownExercise;
    final max = watchPercentLoad(ref, slot)?.max;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    return ProgressionTile(
      icon: Icons.percent_rounded,
      label: l10n.editPercentMaxOf,
      title: nameOf(slot.maxExerciseId),
      help: max != null
          ? l10n.editPercentMaxKnown(
              '${formatNumber(unit.fromKg(max), l10n.localeName)} '
              '${unit.shownIn(l10n.localeName)}',
            )
          : isBodyweightExercise(exercises[slot.exerciseId])
          ? l10n.editPercentMaxBodyweight
          : l10n.editPercentMaxUnknown,
      onTap: () => _choose(context, l10n, nameOf),
    );
  }

  static const _another = '';

  Future<void> _choose(
    BuildContext context,
    AppLocalizations l10n,
    String Function(String id) nameOf,
  ) async {
    final router = GoRouter.of(context);
    final picked = await showOptionSheet<String>(
      context,
      title: l10n.editPercentMaxOf,
      groups: [
        SheetOptionGroup([
          for (final id in {slot.exerciseId, slot.maxExerciseId})
            SheetOption(id, nameOf(id)),
          SheetOption(_another, l10n.editPercentMaxAnother),
        ]),
      ],
      selected: {slot.maxExerciseId},
    );
    final choice = picked?.firstOrNull;
    if (choice == null) return;
    final id = choice == _another
        ? await router.push<String>(exercisePickerRoute)
        : choice;
    if (id != null) onChanged(withPercentOf(slot, id));
  }
}
