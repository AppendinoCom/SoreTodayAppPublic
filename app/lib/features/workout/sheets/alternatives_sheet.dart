import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/gym_providers.dart';
import '../../coaching/coaching.dart';
import '../../../data/providers.dart';
import '../../../data/recovery_providers.dart';
import '../../../domain/gym/gym.dart';
import '../../../domain/gym/gym_fit.dart';
import '../../../domain/gym/substitutes.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/muscle_labels.dart';
import '../../exercises/exercise_form_sheet.dart';
import '../workout_controller.dart';
import '../workout_widgets.dart';
import 'alternative_choice.dart';

/// What to do in a slot instead of its exercise: one of the plan's
/// alternatives, the program's own exercise again, an exercise for the
/// same muscle that the gym allows, any exercise of the library, or a new
/// one of the lifter's own; for this workout only or from this day on.
Future<void> showAlternativesSheet(
  BuildContext context, {
  required String workoutId,
  required ExerciseSheet sheet,
}) => showAppSheet<void>(
  context,
  (context) => _AlternativesSheet(workoutId: workoutId, sheetKey: sheet.key),
);

/// How many exercises are suggested: more when the planned one cannot be
/// done in the gym.
const _fewSuggestions = 4;
const _manySuggestions = 6;

class _AlternativesSheet extends ConsumerStatefulWidget {
  const _AlternativesSheet({required this.workoutId, required this.sheetKey});

  final String workoutId;
  final String sheetKey;

  @override
  ConsumerState<_AlternativesSheet> createState() => _AlternativesSheetState();
}

class _AlternativesSheetState extends ConsumerState<_AlternativesSheet> {
  String? _picked;

  /// The exercise chosen from the library or made here, shown as one more
  /// choice.
  String? _added;
  bool _fromNowOn = false;

  Future<void> _swap(ExerciseSheet sheet) async {
    final picked = _picked;
    if (picked == null) return;
    final navigator = Navigator.of(context);
    await ref
        .read(workoutProvider(widget.workoutId).notifier)
        .swapExercise(sheet, picked, fromNowOn: _fromNowOn);
    navigator.pop();
  }

  /// Makes an exercise of the lifter's own, like the one it is to replace,
  /// and picks it.
  Future<void> _create(WorkoutView view, ExerciseSheet sheet) async {
    final slot = view.baseSlotOf(sheet) ?? sheet.slot;
    final created = await showExerciseForm(
      context,
      like: view.exercises[slot?.exerciseId],
      measured: slot?.inputMode ?? SetInputMode.numeric,
    );
    if (created != null && mounted) _add(created.id);
  }

  Future<void> _chooseFromLibrary(ExerciseSheet sheet) async {
    final id = await context.push<String>(exercisePickerRoute);
    if (id != null && mounted && id != sheet.exerciseId) _add(id);
  }

  void _add(String exerciseId) => setState(() {
    _added = exerciseId;
    _picked = exerciseId;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(workoutProvider(widget.workoutId)).value;
    final sheet = view?.sheetOf(widget.sheetKey);
    if (view == null || sheet == null) return const SizedBox.shrink();
    final gym = ref.watch(activeGymProvider);
    final choices = _Choices.of(
      view,
      sheet,
      gym: gym,
      trained: ref.watch(exerciseUseProvider).keys.toSet(),
      // An exercise made a moment ago is not in the view yet.
      added:
          view.exercises[_added] ??
          ref.watch(exerciseCatalogueProvider).value?[_added],
    );
    final original = choices.original;
    return SheetFrame(
      title: l10n.alternativesTitle,
      subtitle: original == null ? null : l10n.alternativesFor(original.name),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                ..._choiceRows(l10n, choices, gym),
                const SizedBox(height: 4),
                _moreWays(l10n, view, sheet),
              ],
            ),
          ),
          if (choices.hasAny) ...[
            // Only the coach changes a plan they manage.
            if (watchPlanManager(ref) == null) ...[
              const SizedBox(height: 16),
              Segments<bool>(
                options: {
                  false: l10n.swapThisWorkout,
                  true: l10n.swapFromNowOn,
                },
                picked: _fromNowOn,
                onPicked: (value) => setState(() => _fromNowOn = value),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _picked == null ? null : () => _swap(sheet),
              child: Text(l10n.actionSwap),
            ),
          ],
        ],
      ),
    );
  }

  /// What keeps [exercise] from being done in [gym], in words; `null`
  /// when nothing does.
  String? _missingNote(AppLocalizations l10n, Exercise exercise, Gym? gym) {
    if (gym == null) return null;
    final missing = missingEquipment(exercise, gym);
    if (missing.isEmpty) return null;
    return l10n.gymMissing(
      gym.name,
      [for (final id in missing) equipmentLabel(l10n, id)].join(', '),
    );
  }

  /// The exercise being done, the plan's choices, the one the lifter chose
  /// or made and what else the gym allows for the muscle.
  List<Widget> _choiceRows(AppLocalizations l10n, _Choices choices, Gym? gym) {
    final c = context.c;
    final original = choices.original;
    final current = choices.current;
    AlternativeChoice choice(Exercise exercise, {String? tag}) =>
        AlternativeChoice(
          key: Key('alternative_${exercise.id}'),
          exercise: exercise,
          tag: tag,
          warning: _missingNote(l10n, exercise, gym),
          isPicked: _picked == exercise.id,
          onTap: () => setState(() => _picked = exercise.id),
        );

    final currentMissing = current == null
        ? null
        : _missingNote(l10n, current, gym);
    return [
      if (currentMissing != null) MissingBanner(currentMissing),
      if (current != null)
        AlternativeChoice(
          exercise: current,
          tag: l10n.alternativeCurrent,
          isPicked: false,
          onTap: null,
        ),
      for (final exercise in choices.planned)
        choice(
          exercise,
          tag: exercise.id == original?.id ? l10n.alternativeOriginal : null,
        ),
      if (choices.added != null) choice(choices.added!),
      if (choices.planned.isEmpty && choices.suggested.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            gym == null ? l10n.alternativesEmpty : l10n.gymSuggestedNone,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        ),
      if (choices.suggested.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
          child: Text(
            gym == null ? l10n.gymSuggestedAny : l10n.gymSuggested(gym.name),
            style: AppText.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: c.mu,
            ),
          ),
        ),
        for (final exercise in choices.suggested)
          choice(
            exercise,
            tag: choices.trained.contains(exercise.id)
                ? l10n.gymTrainedBefore
                : null,
          ),
      ],
    ];
  }

  /// The ways to an exercise that is not listed.
  Widget _moreWays(
    AppLocalizations l10n,
    WorkoutView view,
    ExerciseSheet sheet,
  ) {
    final c = context.c;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ActionPill(
          key: const Key('alternatives_library'),
          label: l10n.gymChooseFromLibrary,
          icon: Icons.search_rounded,
          color: c.ac,
          onTap: () => _chooseFromLibrary(sheet),
        ),
        ActionPill(
          key: const Key('alternatives_create'),
          label: l10n.customExercise,
          icon: Icons.add_rounded,
          color: c.ac,
          onTap: () => _create(view, sheet),
        ),
      ],
    );
  }
}

/// What the sheet offers for one slot.
class _Choices {
  const _Choices({
    required this.original,
    required this.current,
    required this.planned,
    required this.suggested,
    required this.added,
    required this.trained,
  });

  /// Puts the choices for [sheet] together.
  factory _Choices.of(
    WorkoutView view,
    ExerciseSheet sheet, {
    required Gym? gym,
    required Set<String> trained,
    required Exercise? added,
  }) {
    final original = view.exercises[view.originalExerciseIdOf(sheet)];
    final current = view.exercises[sheet.exerciseId];
    final planned = view.plannedChoicesOf(sheet);
    final shown = {sheet.exerciseId, for (final e in planned) e.id};
    final like = original ?? current;
    final isMissing = current != null && gym != null && !canDoIn(current, gym);
    return _Choices(
      original: original,
      current: current,
      planned: planned,
      trained: trained,
      added: added == null || shown.contains(added.id) ? null : added,
      suggested: like == null
          ? const []
          : rankSubstitutes(
              like,
              view.exercises.values,
              gym: gym,
              trained: trained,
              except: {...shown, ?added?.id},
              limit: isMissing ? _manySuggestions : _fewSuggestions,
            ),
    );
  }

  /// The exercise the program has in the slot.
  final Exercise? original;

  /// The exercise being done in the slot now.
  final Exercise? current;

  /// The program's own exercise when another is being done, and the
  /// alternatives the plan names.
  final List<Exercise> planned;

  /// Exercises for the same muscle that the gym allows, best first.
  final List<Exercise> suggested;

  /// The exercise the lifter chose from the library or made here, unless
  /// it is already among the others.
  final Exercise? added;

  /// The ids of the exercises the lifter has trained.
  final Set<String> trained;

  bool get hasAny =>
      planned.isNotEmpty || suggested.isNotEmpty || added != null;
}
