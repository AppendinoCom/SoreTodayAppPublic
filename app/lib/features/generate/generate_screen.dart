import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/recovery_providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/generator/conditioning.dart';
import '../../domain/generator/session_target.dart';
import '../../domain/generator/smart_workout.dart';
import '../../domain/generator/workout_focus.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import 'adapted_day_offer.dart';
import 'generate_controller.dart';
import 'generate_widgets.dart';
import 'smart_actions.dart';
import 'smart_day_cards.dart';
import '../common/day_advice_view.dart';
import '../common/proposal_day.dart';
import '../common/today_done_card.dart';
import '../week_planner/week_planner.dart';
import 'smart_ahead.dart';
import 'smart_header.dart';
import 'smart_options.dart';
import 'smart_readiness_line.dart';
import 'smart_start.dart';
import '../wellness/wellness.dart' show ReadinessOfferNotice;
import '../common/glass/glass.dart';
import '../common/notice/notice.dart';

/// A Smart workout for today (or, after lifting today, for the next
/// lifting day), made from the gym, the time, the lifter's
/// goal, history and recovery: the proposal can be changed, shuffled,
/// saved as a routine and started.
class GenerateScreen extends ConsumerStatefulWidget {
  const GenerateScreen({this.focus, this.showNext = false, super.key});

  /// The split day to propose first, as the week plan asks for one.
  final WorkoutFocus? focus;

  /// Once today is covered, open on the proposal for the next lifting
  /// day instead of what today already has.
  final bool showNext;

  @override
  ConsumerState<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends ConsumerState<GenerateScreen> {
  bool _starting = false;

  /// Once today is covered, the lifter asked to see the next day's
  /// proposal.
  late bool _showNext = widget.showNext;

  GenerateController get _controller => ref.read(generateProvider.notifier);

  @override
  void initState() {
    super.initState();
    final focus = widget.focus;
    if (focus == null || focus == WorkoutFocus.auto) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.setChoice(SplitSession(focus));
    });
  }

  late final SmartActions _actions = SmartActions(
    context: () => context,
    ref: ref,
    controller: () => _controller,
  );

  /// Runs [start] once, then replaces this screen with the workout.
  Future<void> _open(Future<String?> Function() start) async {
    if (_starting) return;
    setState(() => _starting = true);
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    try {
      final workoutId = await start();
      if (!mounted) return;
      if (workoutId == null) {
        setState(() => _starting = false);
        return;
      }
      context.pushReplacement(workoutRoute(workoutId));
    } on Object {
      notices.error(l10n.genStartFailed);
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(generateProvider);
    // Starting asks whether a free workout is still open; a provider no
    // one listens to is paused and would never answer, so keep it heard
    // when this screen is opened directly (a link, a restored route).
    ref.watch(openFreeWorkoutProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.smartTitle),
        actions: [
          IconButton(
            key: const Key('gen_profile'),
            tooltip: l10n.profileTitle,
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () => context.push(trainingProfileRoute),
          ),
        ],
      ),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => state == null
            ? const Center(child: CircularProgressIndicator())
            : _body(context, state),
      ),
      bottomNavigationBar: state == null || !_proposes(state)
          ? null
          : _bottom(context, state),
    );
  }

  /// Whether a workout is proposed: not while one is in progress, and
  /// once today is covered only when the lifter asks to train again or
  /// to see the next day's.
  bool _proposes(GenerateState state) => switch (state.smartDay.entry) {
    SmartContinue() => false,
    SmartForToday() => true,
    SmartForLater() => state.smartDay.againToday || _showNext,
  };

  /// What today's training puts above the proposal: the day it is for
  /// and why, or the second session chosen.
  List<Widget> _dayOf(GenerateState state) {
    final smart = state.smartDay;
    final entry = smart.entry;
    if (entry is SmartForLater && smart.againToday) {
      return [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ProposalDayPill(state.day),
          ),
        ),
        SmartAgainCard(
          next: entry.day,
          onBack: () => _controller.setAgainToday(false),
        ),
      ];
    }
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: DayAdviceNote(entry.advice),
      ),
      if (entry is SmartForLater)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            key: const ValueKey('gen_hide_next'),
            onPressed: () => setState(() => _showNext = false),
            child: Text(AppLocalizations.of(context).daHideNext),
          ),
        ),
    ];
  }

  /// Today is covered: what it has and what comes next, with training
  /// again today or seeing the next day's workout as quiet choices.
  Widget _covered(BuildContext context, SmartForLater entry) {
    final l10n = AppLocalizations.of(context);
    final planned = entry.planned;
    return TodayDoneCard(
      advice: entry.advice,
      nextWhat: planned == null ? null : plannedTitle(l10n, planned),
      actions: [
        QuietAction(
          key: const ValueKey('gen_again_today'),
          label: l10n.dtTrainAgain,
          icon: Icons.replay_rounded,
          onPressed: () => _controller.setAgainToday(true),
        ),
        QuietAction(
          key: const ValueKey('gen_see_next'),
          label: l10n.daSeeWorkout(proposalDayInline(l10n, entry.day)),
          icon: Icons.event_rounded,
          onPressed: () => setState(() => _showNext = true),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, GenerateState state) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final workout = state.workout;
    if (state.smartDay.entry case SmartContinue(:final workoutId)) {
      return ListView(
        key: const Key('gen_list'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24).underBars(context),
        children: [SmartContinueCard(workoutId: workoutId)],
      );
    }
    if (!_proposes(state)) {
      return ListView(
        key: const Key('gen_list'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24).underBars(context),
        children: [_covered(context, state.smartDay.entry as SmartForLater)],
      );
    }
    final offer = ref.watch(adaptedDayOfferProvider(state.gym)).value;
    final warmUp =
        workout.conditioning?.placement == CardioBlockPlacement.warmUp;
    return ListView(
      key: const Key('gen_list'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24).underBars(context),
      children: [
        if (offer != null) ...[
          AdaptedDayCard(
            offer: offer,
            onStart: _starting
                ? null
                : () => _open(() => ref.read(startAdaptedDayProvider)(offer)),
          ),
          const SizedBox(height: 12),
        ],
        ..._dayOf(state),
        SmartOptions(
          state: state,
          onGym: () => _actions.pickGym(state),
          onChoice: () => _actions.pickChoice(state),
        ),
        SmartAheadCard(
          state: state,
          today: state.smartDay.training.day,
          onPlanAsUsual: _controller.setPlanAsUsual,
        ),
        // The day's offer when it has no answer yet (READINESS_PLAN.md
        // §11.6); an answer here is the day's answer everywhere.
        if (state.day.isToday) const ReadinessOfferNotice(smart: true),
        SmartSummary(state: state),
        if (workout.picks.isEmpty)
          EmptyHint(
            icon: Icons.fitness_center_rounded,
            title: l10n.genEmptyTitle,
            body: l10n.genEmptyBody,
          ),
        if (warmUp) ..._cardioOf(context, workout, _controller),
        for (final (index, pick) in workout.picks.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PickCard(
              key: ValueKey('gen_pick_${workout.routine.slots[index].id}'),
              index: index,
              pick: pick,
              slot: workout.routine.slots[index],
              unit: state.prefs.weightUnit,
              onTap: () => context.push(exerciseRoute(pick.exercise.id)),
              onReplace: () => _actions.replace(state, index),
              onMore: () => _actions.more(state, index),
              cut: workout.cutAt(index),
            ),
          ),
        if (!warmUp) ..._cardioOf(context, workout, _controller),
        if (smartHeldNote(l10n, workout) case final note?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              note,
              key: const Key('gen_held_note'),
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton.icon(
              key: const Key('gen_add'),
              onPressed: () => _actions.add(),
              icon: Icon(Icons.add_rounded, color: c.acd),
              label: Text(l10n.smartAdd),
            ),
            TextButton.icon(
              key: const Key('gen_save'),
              onPressed: workout.picks.isEmpty
                  ? null
                  : () => _actions.saveAsRoutine(state),
              icon: Icon(Icons.bookmark_add_outlined, color: c.acd),
              label: Text(l10n.smartSaveRoutine),
            ),
          ],
        ),
      ],
    );
  }

  /// Shuffle and start.
  Widget _bottom(BuildContext context, GenerateState state) {
    final l10n = AppLocalizations.of(context);
    final start = ref.watch(startGeneratedWorkoutProvider);
    final hasPlan = state.workout.picks.isNotEmpty;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('gen_shuffle'),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  _controller.shuffle();
                },
                icon: const Icon(Icons.shuffle_rounded, size: 20),
                label: _oneLine(l10n.genShuffle),
              ),
            ),
            if (start != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const Key('gen_start'),
                  onPressed: hasPlan && !_starting
                      ? () => _open(
                          () => startSmartWorkout(context, ref, state, start),
                        )
                      : null,
                  child: _oneLine(
                    state.day.isToday ? l10n.genStart : l10n.tsStartEarly,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The session's cardio block, or a way to add one.
List<Widget> _cardioOf(
  BuildContext context,
  SmartWorkout workout,
  GenerateController controller,
) {
  Future<void> change() async {
    final choice = await pickCardioBlock(context);
    if (choice != null) controller.setCardio(choice);
  }

  final block = workout.conditioning;
  return [
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: block == null
          ? Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('gen_cardio_add'),
                onPressed: change,
                icon: const Icon(Icons.directions_run_rounded),
                label: Text(AppLocalizations.of(context).smartCardioAdd),
              ),
            )
          : ConditioningCard(
              block: block,
              before: workout.readiness.blockBefore,
              onRemove: controller.dropConditioning,
              onChange: change,
            ),
    ),
  ];
}

/// A button's label that shrinks before it wraps.
Widget _oneLine(String text) => FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(text, maxLines: 1, softWrap: false),
);
