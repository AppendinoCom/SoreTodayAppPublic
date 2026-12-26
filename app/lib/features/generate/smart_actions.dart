import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/gym_providers.dart';
import '../../data/providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/generator/load_advice.dart';
import '../../domain/generator/smart_workout.dart';
import '../../domain/gym/gym.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/routine.dart';
import '../../domain/model/slot.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/exercise_media/exercise_thumbnail.dart';
import '../common/option_sheet.dart';
import 'generate_controller.dart';
import 'smart_focus_sheet.dart';
import 'smart_labels.dart';
import 'smart_sheets.dart';
import '../common/notice/notice.dart';

/// Stands for "choose from the library" among the substitutes.
const _fromLibrary = '\u0000library';

/// Stands for "manage gyms" among the gyms.
const _manageGyms = '\u0000manage';

/// The note a slot carries into the workout when the weight is a first
/// guess the tips cannot make: never done, or worked out from another
/// rep range or lift.
String? firstTimeNote(AppLocalizations l10n, SmartPick pick, WeightUnit unit) {
  final load = pick.load;
  if (load == null || load.source == LoadSource.progression) return null;
  return l10n.smartFirstNote(loadText(l10n, load.kilograms, unit));
}

/// What the Smart workout screen does on a tap: sheets, pickers and the
/// changes they lead to.
class SmartActions {
  SmartActions({
    required this.context,
    required this.ref,
    required this.controller,
  });

  final BuildContext Function() context;
  final WidgetRef ref;
  final GenerateController Function() controller;

  AppLocalizations get _l10n => AppLocalizations.of(context());

  Future<void> pickGym(GenerateState state) async {
    final ctx = context();
    final c = ctx.c;
    final gyms = ref.read(gymsProvider).value ?? const <Gym>[];
    final chosen = await showOptionSheet<String>(
      ctx,
      title: _l10n.genGym,
      noneLabel: _l10n.genGymNone,
      selected: {?state.gym?.id},
      groups: [
        SheetOptionGroup([
          for (final gym in gyms)
            SheetOption(
              gym.id,
              gym.name,
              leading: Icon(Icons.location_on_outlined, size: 20, color: c.mu),
            ),
          SheetOption(
            _manageGyms,
            _l10n.genManageGyms,
            leading: Icon(Icons.tune_rounded, size: 20, color: c.mu),
          ),
        ]),
      ],
    );
    if (chosen == null || !ctx.mounted) return;
    final id = chosen.firstOrNull;
    if (id == _manageGyms) {
      await ctx.push(gymsRoute);
      return;
    }
    controller().setGym(gyms.where((gym) => gym.id == id).firstOrNull);
  }

  Future<void> pickChoice(GenerateState state) async {
    final choice = await showSmartFocusSheet(context(), state.choice);
    if (choice != null) controller().setChoice(choice);
  }

  Future<void> replace(GenerateState state, int index) async {
    final ctx = context();
    final c = ctx.c;
    final chosen = await showOptionSheet<String>(
      ctx,
      title: _l10n.genReplaceTitle(state.workout.picks[index].exercise.name),
      groups: [
        SheetOptionGroup([
          for (final exercise in controller().substitutesFor(index))
            SheetOption(
              exercise.id,
              exercise.name,
              leading: ExerciseThumbnail(
                exercise: exercise,
                width: 44,
                height: 44,
                radius: 10,
              ),
            ),
          SheetOption(
            _fromLibrary,
            _l10n.gymChooseFromLibrary,
            leading: Icon(Icons.search_rounded, size: 20, color: c.ac),
          ),
        ]),
      ],
    );
    if (chosen == null || chosen.isEmpty || !ctx.mounted) return;
    var id = chosen.first;
    if (id == _fromLibrary) {
      final picked = await ctx.push<String>(exercisePickerRoute);
      if (picked == null) return;
      id = picked;
    }
    final exercise = ref.read(exerciseCatalogueProvider).value?[id];
    if (exercise != null) controller().replace(index, exercise);
  }

  Future<void> add() async {
    final picked = await context().push<String>(exercisePickerRoute);
    if (picked == null) return;
    final exercise = ref.read(exerciseCatalogueProvider).value?[picked];
    if (exercise != null) controller().add(exercise);
  }

  Future<void> more(GenerateState state, int index) async {
    final count = state.workout.picks.length;
    final name = state.workout.picks[index].exercise.name;
    final action = await showPickActions(
      context(),
      name: name,
      canMoveUp: index > 0,
      canMoveDown: index < count - 1,
    );
    if (action == null) return;
    HapticFeedback.selectionClick();
    switch (action) {
      case PickAction.replace:
        await replace(state, index);
      case PickAction.sets:
        final slot = state.workout.routine.slots[index];
        final working = slot.sets.where((s) => s.type != SetType.warmup);
        final sets = await showSetsSheet(context(), working.length);
        if (sets != null) controller().setSets(index, sets);
      case PickAction.up:
        controller().move(index, index - 1);
      case PickAction.down:
        controller().move(index, index + 1);
      case PickAction.less:
        await controller().recommendLess(index);
        _tell(_l10n.smartLessDone(name));
      case PickAction.never:
        await controller().neverRecommend(index);
        _tell(_l10n.smartNeverDone(name));
      case PickAction.remove:
        controller().remove(index);
    }
  }

  /// Keeps the proposal as one of the lifter's routines.
  Future<void> saveAsRoutine(GenerateState state) async {
    final l10n = _l10n;
    final ids = const Uuid().v7;
    final plan = state.workout.planToStart(
      sessionTitle(l10n, state.workout),
      noteOf: (pick) => firstTimeNote(l10n, pick, state.prefs.weightUnit),
    );
    final routine = Routine(
      id: ids(),
      name: plan.name,
      progression: plan.progression,
      slots: [
        for (final slot in plan.slots)
          Slot.fromJson({...slot.toJson(), 'id': ids()}),
      ],
    );
    await ref
        .read(routineRepositoryProvider)
        .save(routine, at: ref.read(clockProvider)());
    _tell(l10n.smartSaved);
  }

  void _tell(String text) {
    final ctx = context();
    if (!ctx.mounted) return;
    Notices.of(ctx).show(text);
  }
}
