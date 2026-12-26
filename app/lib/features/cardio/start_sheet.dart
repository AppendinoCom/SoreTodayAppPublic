import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/free_cardio_providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/cardio/cardio_block.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_template.dart';
import '../../domain/cardio/session_goal.dart';
import '../../domain/cardio/start_choice.dart';
import '../../domain/wellness/eased_cardio.dart';
import '../../domain/wellness/workout_readiness.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/choices/choice_sheet.dart';
import '../../data/cardio_providers.dart';
import '../common/notice/notice.dart';
import '../common/stats/stats_widgets.dart';
import 'builder/builder_text.dart';
import 'builder/session_builder.dart';
import 'cardio_labels.dart';
import 'goal_picker.dart';
import 'goal_text.dart';
import '../wellness/wellness.dart';

/// One sheet per activity with the three ways to start it: Just go, Set
/// a goal, Build (a session from blocks). It opens on the way and values
/// the activity was last started with, so the next start is one more tap.
Future<void> showCardioStartSheet(
  BuildContext context,
  CardioModality modality,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  builder: (_) => CardioStartSheet(modality: modality, host: context),
);

class CardioStartSheet extends ConsumerStatefulWidget {
  const CardioStartSheet({
    required this.modality,
    required this.host,
    super.key,
  });

  final CardioModality modality;

  /// The screen that opened the sheet: it opens the workout.
  final BuildContext host;

  @override
  ConsumerState<CardioStartSheet> createState() => _CardioStartSheetState();
}

class _CardioStartSheetState extends ConsumerState<CardioStartSheet> {
  late final StartChoice _last = ref.read(
    startChoiceOfProvider(widget.modality),
  );
  late StartWay _way = _last.way;
  late SessionGoal? _goal = _last.goal ?? const SessionGoal.time(1200);

  /// A day answered *Go lighter* for Readiness: the builder opens on *Fat
  /// burn* and a quarter less time (READINESS_PLAN.md §11.5). Any
  /// template still works; it only preselects.
  late final bool _readinessLow =
      ref.read(todayReadinessEaseProvider) == ReadinessEase.lighter;
  late CardioTemplate _template = _readinessLow
      ? CardioTemplate.fatBurn
      : _last.lastTemplate ?? CardioTemplate.fatBurn;
  late List<CardioBlock> _blocks = _readinessLow || _last.blocks == null
      ? templateBlocks(
          _template,
          _modality,
          minutes: _readinessLow
              ? guidedPreselection(_lastMinutes).minutes
              : _lastMinutes,
        )
      : _last.blocks!;
  late final int _lastMinutes = _last.minutes ?? templateMinutes;
  String? _error;
  bool _starting = false;

  CardioModality get _modality => widget.modality;

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context);
    final goal = _goal;
    if (_way == StartWay.goal && (goal == null || goal.isOpen)) {
      return setState(() => _error = l10n.cardioGoalInvalid);
    }
    if (_starting) return;
    setState(() => _starting = true);
    final host = widget.host;
    final navigator = Navigator.of(context);
    try {
      final id = await _startWorkout(l10n);
      if (id == null) return setState(() => _starting = false);
      await ref
          .read(lastStartChoicesProvider.notifier)
          .remember(
            _modality,
            StartChoice(
              way: _way,
              goal: goal,
              template: _template,
              blocks: _blocks,
              minutes: _minutes,
            ),
          );
      navigator.pop();
      // A built session opens on its live view, ready to start.
      final route = _way == StartWay.guided
          ? workoutLiveRoute(id)
          : workoutRoute(id);
      if (host.mounted) await host.push(route);
    } on Object {
      if (mounted) {
        setState(() {
          _starting = false;
          _error = l10n.cardioStartFailed;
        });
      }
    }
  }

  /// Starts the workout the way stands at; its id, `null` when workouts
  /// cannot be started here.
  Future<String?> _startWorkout(AppLocalizations l10n) async {
    final unit = ref.read(distanceUnitProvider);
    if (_way == StartWay.guided) {
      final start = ref.read(startBuiltCardioProvider);
      return start?.call(_modality, _template, _blocks, _builtName(l10n));
    }
    final goal = _way == StartWay.goal ? _goal! : const SessionGoal.open();
    final start = ref.read(startFreeCardioProvider);
    final name = freeSessionName(l10n, _modality, goal, unit);
    return start?.call(_modality, goal, name);
  }

  int get _minutes => (blocksSeconds(_blocks) / 60).round();

  /// `Fat burn · 37 min`.
  String _builtName(AppLocalizations l10n) =>
      l10n.cardioGuidedName(templateLabel(l10n, _template), _minutes);

  Future<void> _saveRoutine() async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final name = '${_builtName(l10n)} · ${modalityLabel(l10n, _modality)}';
    await ref
        .read(saveCardioRoutineProvider)
        .call(builtSession(_template, _modality, _blocks), name);
    notices.show(l10n.builderRoutineSaved(name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    // Starting asks whether a free workout is still open; a provider no
    // one listens to is paused and would never answer.
    ref.watch(openFreeWorkoutProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Above the scrolling part, so a tall sheet never scrolls its
          // title away.
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SheetHeader(
              key: const Key('cardio_start_title'),
              title: modalityLabel(l10n, _modality),
              leading: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Icon(modalityIcon(_modality), color: c.ac),
              ),
            ),
          ),
          Flexible(child: _scrolling(l10n)),
        ],
      ),
    );
  }

  Widget _scrolling(AppLocalizations l10n) {
    final c = context.c;
    return SingleChildScrollView(
      key: const Key('cardio_start_sheet'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 14),
          SegmentedPicker<StartWay>(
            key: const Key('cardio_start_way'),
            values: StartWay.values,
            selected: _way,
            height: 38,
            labelOf: (way) => switch (way) {
              StartWay.justGo => l10n.cardioWayJustGo,
              StartWay.goal => l10n.cardioWayGoal,
              StartWay.guided => l10n.cardioWayGuided,
            },
            onChanged: (way) => setState(() {
              _way = way;
              _error = null;
              _goal ??= const SessionGoal.time(1200);
            }),
          ),
          const SizedBox(height: 16),
          _body(l10n),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                error,
                key: const Key('cardio_goal_error'),
                style: AppText.secondary.copyWith(color: c.rd),
              ),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const Key('cardio_goal_start'),
            icon: const Icon(Icons.play_arrow_rounded),
            onPressed:
                _starting || (_way == StartWay.guided && !canRunBlocks(_blocks))
                ? null
                : _start,
            label: Text(l10n.cardioGoalStart),
          ),
          if (_way == StartWay.guided && canRunBlocks(_blocks))
            TextButton(
              key: const Key('builder_save_routine'),
              onPressed: _starting ? null : _saveRoutine,
              child: Text(l10n.builderSaveRoutine),
            ),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l10n) => switch (_way) {
    StartWay.justGo => Text(
      _modality.hasDistance
          ? l10n.cardioJustGoLine
          : l10n.cardioJustGoLineNoDistance,
      key: const Key('cardio_just_go_line'),
      style: AppText.secondary.copyWith(color: context.c.mu),
    ),
    StartWay.goal => GoalPicker(
      modality: _modality,
      unit: ref.watch(distanceUnitProvider),
      initial: _goal ?? const SessionGoal.open(),
      onChanged: (goal) => setState(() {
        _goal = goal;
        _error = null;
      }),
    ),
    StartWay.guided => SessionBuilder(
      allowDistance: _modality.hasDistance,
      template: _template,
      blocks: _blocks,
      unit: ref.watch(distanceUnitProvider),
      note: _readinessLow ? l10n.builderReadinessLow : null,
      onTemplate: (template) => setState(() {
        _template = template;
        _blocks = templateBlocks(template, _modality, minutes: _lastMinutes);
      }),
      // A template only prefills: once its blocks change the session is
      // the lifter's own, and is named so ("Custom · 45 min").
      onBlocks: (blocks) => setState(() {
        _blocks = blocks;
        _template = CardioTemplate.custom;
      }),
    ),
  };
}
