import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/gym/gym.dart';
import '../../domain/library/equipment.dart';
import '../../domain/library/muscles.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/choice_group.dart';
import '../common/choices/choice_sheet.dart';
import '../common/choices/value_row.dart';
import '../common/equipment_glyph.dart';
import '../common/exercise_placeholder.dart' show regionColorsOf;
import '../common/option_sheet.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import 'exercise_filter_text.dart';
import 'exercise_list_logic.dart';

/// Opens the filters of an exercise list over [filter] and gives back
/// the filter to show, or `null` when the lifter left without choosing.
/// [gym] is where they train; with one, a switch keeps the list to what
/// it has.
Future<ExerciseFilter?> showExerciseFilterSheet(
  BuildContext context, {
  required ExerciseFilter filter,
  required ExerciseIndex index,
  Gym? gym,
}) => showChoiceSheet<ExerciseFilter>(
  context,
  builder: (context) => _FilterPage(initial: filter, index: index, gym: gym),
);

class _FilterPage extends StatefulWidget {
  const _FilterPage({required this.initial, required this.index, this.gym});

  final ExerciseFilter initial;
  final ExerciseIndex index;
  final Gym? gym;

  @override
  State<_FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<_FilterPage> {
  late var _draft = widget.initial;

  int _count(ExerciseFilter filter) => widget.index.count(filter);

  void _set(ExerciseFilter draft) => setState(() => _draft = draft);

  Future<void> _pickMuscle() {
    final l10n = AppLocalizations.of(context);
    final known = muscleVocabulary.toSet();
    // What a muscle alone finds with the other filters: the count does
    // not shrink or grow with the muscles ticked beside it.
    int countOf(String muscle) => _count(_draft.copyWith(muscles: {muscle}));
    return pushChoiceList<String>(
      context,
      title: l10n.libFilterMuscle,
      backLabel: l10n.choiceFilter,
      noneLabel: l10n.libFilterAllMuscles,
      multiple: true,
      tickGroups: true,
      selected: _draft.muscles,
      onChanged: (picked) => _set(_draft.copyWith(muscles: picked)),
      groups: [
        for (final region in MuscleRegion.values)
          SheetOptionGroup([
            for (final muscle in [
              ...musclesByRegion[region]!,
              // Names only programs use are filed last.
              if (region == MuscleRegion.other)
                ...widget.index.muscles.where(
                  (muscle) => muscle.isNotEmpty && !known.contains(muscle),
                ),
            ])
              if (_draft.muscles.contains(muscle) || countOf(muscle) > 0)
                SheetOption(
                  muscle,
                  muscleLabel(l10n, muscle),
                  count: countOf(muscle),
                  leading: _Dot(regionColorsOf(context, muscle).ink),
                ),
          ], title: regionLabel(l10n, region)),
      ],
    );
  }

  Future<void> _pickEquipment() {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    int countOf(String id) => _count(_draft.copyWith(equipment: {id}));
    return pushChoiceList<String>(
      context,
      title: l10n.libFilterEquipment,
      backLabel: l10n.choiceFilter,
      multiple: true,
      tickGroups: true,
      selected: _draft.equipment,
      onChanged: (picked) => _set(_draft.copyWith(equipment: picked)),
      groups: [
        SheetOptionGroup([
          for (final id in Equipment.all)
            if (_draft.equipment.contains(id) || countOf(id) > 0)
              SheetOption(
                id,
                equipmentLabel(l10n, id),
                count: countOf(id),
                leading: EquipmentGlyph(id, color: c.mu),
              ),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gym = widget.gym;
    final hidden = gym == null
        ? 0
        : _count(_draft.copyWith(gym: () => null)) -
              _count(_draft.copyWith(gym: () => gym));
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(
            title: l10n.choiceFilter,
            leading: TextButton(
              key: const Key('exercise_filter_reset'),
              onPressed: () => _set(clearedFilter(_draft)),
              child: Text(l10n.choiceReset),
            ),
            trailing: TextButton(
              key: const Key('exercise_filter_done'),
              onPressed: () => closeChoiceSheet(context, _draft),
              child: Text(l10n.libDone),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                ChoiceGroup(
                  children: [
                    ValueRow(
                      key: const Key('exercise_filter_muscle'),
                      label: l10n.libFilterMuscle,
                      value: muscleText(l10n, _draft.muscles),
                      isPlaceholder: _draft.muscles.isEmpty,
                      onTap: _pickMuscle,
                    ),
                    ValueRow(
                      key: const Key('exercise_filter_equipment'),
                      label: l10n.libFilterEquipment,
                      value: equipmentText(l10n, _draft.equipment),
                      isPlaceholder: _draft.equipment.isEmpty,
                      onTap: _pickEquipment,
                    ),
                  ],
                ),
                ChoiceLabel(l10n.libFilterShow),
                SegmentedPicker<ExerciseScope>(
                  key: const Key('exercise_filter_scope'),
                  values: ExerciseScope.values,
                  selected: _draft.scope,
                  height: 36,
                  keyOf: (scope) => Key('exercise_scope_${scope.name}'),
                  labelOf: (scope) => scopeText(l10n, scope),
                  onChanged: (scope) => _set(_draft.copyWith(scope: scope)),
                ),
                if (gym != null) ...[
                  const SizedBox(height: 16),
                  ChoiceGroup(
                    children: [
                      ChoiceSwitchRow(
                        key: const Key('exercise_filter_gym'),
                        title: l10n.libFilterOnlyGym(gym.name),
                        hint: _draft.gym == null
                            ? null
                            : l10n.libFilterGymHides(hidden),
                        value: _draft.gym != null,
                        onChanged: (on) =>
                            _set(_draft.copyWith(gym: () => on ? gym : null)),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('exercise_filter_show'),
                  onPressed: () => closeChoiceSheet(context, _draft),
                  child: Text(l10n.libShowResults(_count(_draft))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
