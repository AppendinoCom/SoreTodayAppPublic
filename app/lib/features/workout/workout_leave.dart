import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/workout_sheet/leave_workout.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cardio/gps/gps_sessions.dart';
import '../cardio/segment_clocks.dart';
import '../common/rest_alerts_prompt.dart';
import 'cardio/cardio_stopwatch.dart';
import 'set_drafts.dart';
import 'sheets/routine_offer.dart';
import 'sheets/summary_sheet.dart';
import 'workout_changes.dart';
import 'workout_controller.dart';

/// Leaves the workout's screen: back to where it was opened from, or to
/// Today when nothing is below it (opened from the lock screen).
void leaveWorkoutScreen(BuildContext context) {
  final router = GoRouter.of(context);
  router.canPop() ? router.pop() : router.go(todayRoute);
}

/// Finishes the workout ([isFinishing]) or looks back at a finished one:
/// the summary, then, after finishing, the way off the screen.
Future<void> showWorkoutSummary(
  BuildContext context,
  WidgetRef ref, {
  required String workoutId,
  required WorkoutView view,
  required bool isFinishing,
}) async {
  final controller = ref.read(workoutProvider(workoutId).notifier);
  final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
  final summary = isFinishing
      ? await controller.finish()
      : await controller.summary();
  final offer = await controller.routineOffer();
  if (!context.mounted) return;
  await showSummarySheet(
    context,
    summary: summary,
    exercises: view.exercises,
    unit: prefs.weightUnit,
    workoutId: workoutId,
    routineOffer: offer == null
        ? null
        : RoutineOfferButton(
            workoutId: workoutId,
            offer: offer,
            name: view.name,
          ),
  );
  // A lifter from before the offer existed gets it here, the workout over.
  if (isFinishing && context.mounted) await offerRestAlerts(context, ref);
  if (isFinishing && context.mounted) leaveWorkoutScreen(context);
}

/// The way off an unfinished workout's screen (the back arrow, the back
/// swipe, Android's back): see [leaveActionOf]. A workout only opened is
/// thrown away quietly; one with work in it asks what to do.
class LeaveWorkoutGuard extends ConsumerStatefulWidget {
  const LeaveWorkoutGuard({
    required this.workoutId,
    required this.child,
    super.key,
  });

  final String workoutId;
  final Widget child;

  @override
  ConsumerState<LeaveWorkoutGuard> createState() => _LeaveWorkoutGuardState();
}

class _LeaveWorkoutGuardState extends ConsumerState<LeaveWorkoutGuard> {
  /// The free workout's plan when the screen opened; `false` until known.
  Object? _planAtOpen = false;
  bool _isLeaving = false;

  String get _id => widget.workoutId;

  bool _hasTimers() {
    bool ours(String key) => key.startsWith('$_id/');
    return ref.read(segmentClocksProvider).keys.any(ours) ||
        ref.read(gpsSessionsProvider).keys.any(ours) ||
        ref.read(cardioStopwatchProvider).keys.any(ours);
  }

  Future<void> _leave() async {
    if (_isLeaving) return;
    _isLeaving = true;
    try {
      await _decide();
    } finally {
      _isLeaving = false;
    }
  }

  Future<void> _decide() async {
    final view = ref.read(workoutProvider(_id)).value;
    final action = leaveActionOf(
      view?.workout,
      LeaveContext(
        planAtOpen: _planAtOpen is String ? _planAtOpen! as String : null,
        hasTypedValues: ref.read(setDraftsProvider(_id)).hasAny,
        hasTimers: _hasTimers(),
      ),
    );
    switch (action) {
      case LeaveAction.leave:
        return leaveWorkoutScreen(context);
      case LeaveAction.discardQuietly:
        await ref.read(workoutProvider(_id).notifier).discard();
        if (mounted) leaveWorkoutScreen(context);
      case LeaveAction.ask:
        await _ask(view!);
    }
  }

  Future<void> _ask(WorkoutView view) async {
    final choice = await showLeaveWorkoutSheet(context);
    if (!mounted) return;
    switch (choice) {
      case null || LeaveChoice.keepRunning:
        leaveWorkoutScreen(context);
      case LeaveChoice.finish:
        await showWorkoutSummary(
          context,
          ref,
          workoutId: _id,
          view: view,
          isFinishing: true,
        );
      case LeaveChoice.discard:
        await discardWorkout(context, ref, _id);
      case LeaveChoice.stay:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(workoutProvider(_id)).value;
    if (view != null && _planAtOpen == false) {
      _planAtOpen = planKey(view.workout);
    }
    final isOpen = view != null && !view.isFinished;
    return PopScope(
      canPop: !isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Stack(
        children: [
          widget.child,
          // iOS gives up its back swipe while the pop is held back; a swipe
          // from the left edge takes the same way out.
          if (isOpen)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 20,
              child: GestureDetector(
                key: const Key('leave_workout_edge'),
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) > 200) _leave();
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// What the lifter wants when leaving a workout with work in it.
enum LeaveChoice { keepRunning, finish, discard, stay }

/// Asks [LeaveChoice]; a tap outside the sheet keeps the workout running.
Future<LeaveChoice?> showLeaveWorkoutSheet(BuildContext context) =>
    showModalBottomSheet<LeaveChoice>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) => const _LeaveWorkoutSheet(),
    );

class _LeaveWorkoutSheet extends StatelessWidget {
  const _LeaveWorkoutSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    void pick(LeaveChoice choice) => Navigator.of(context).pop(choice);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          key: const Key('leave_workout_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.leaveWorkoutTitle,
              style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.leaveWorkoutBody,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => pick(LeaveChoice.keepRunning),
              child: Text(l10n.keepWorkoutRunning),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => pick(LeaveChoice.finish),
              child: Text(l10n.finishWorkout),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => pick(LeaveChoice.discard),
              style: OutlinedButton.styleFrom(foregroundColor: c.rd),
              child: Text(l10n.rtDiscardWorkout),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => pick(LeaveChoice.stay),
              style: TextButton.styleFrom(foregroundColor: c.mu),
              child: Text(l10n.sheetCancel),
            ),
          ],
        ),
      ),
    );
  }
}
