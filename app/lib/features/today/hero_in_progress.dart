import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../common/effort_shown.dart';
import '../../data/providers.dart';
import '../../domain/today/today_hero_state.dart';
import '../../domain/workout_sheet/sheet_progress.dart';
import '../workout/cardio/cardio_plan_text.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../domain/model/workout_time.dart';
import '../program/program.dart';
import '../workout/workout_controller.dart';
import '../workout/workout_leave.dart';
import 'hero_frame.dart';
import 'today_text.dart';

/// A workout of today is open: its name, how long it runs, how far it
/// is, the exercise up next, and Continue.
class InProgressHero extends ConsumerStatefulWidget {
  const InProgressHero({required this.state, super.key});

  final HeroInProgress state;

  @override
  ConsumerState<InProgressHero> createState() => _InProgressHeroState();
}

class _InProgressHeroState extends ConsumerState<InProgressHero> {
  /// The minutes shown move on once a minute.
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  String get _id => widget.state.session.workoutId;

  Future<void> _continue() async {
    await context.push(workoutRoute(_id));
    ref.read(runControllerProvider).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final view = ref.watch(workoutProvider(_id)).value;
    final now = ref.watch(clockProvider)();
    final session = widget.state.session;
    final name =
        view?.name ??
        (view?.isFree ?? false
            ? l10n.rtFreeWorkout
            : sessionName(l10n, session.title));
    final workout = view?.workout;
    // Stands still while the workout is paused.
    final minutes = workout == null ? 0 : activeTime(workout, now).inMinutes;
    final isPaused = workout?.isPaused ?? false;
    final sheets = view?.sheets ?? const [];
    final progress = WorkoutProgress.of(sheets);
    final settled = sheets.where((s) => s.isSettled).length;
    // The exercise being worked on, as the watch shows it.
    final nextKey = view?.focusKey ?? activeSheetKey(sheets);
    final next = sheets.where((s) => s.key == nextKey).firstOrNull;
    final muted = AppText.secondary.copyWith(color: c.mu);
    return HeroFrame(
      name: widget.state.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isPaused ? c.mu : c.ac,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Eyebrow(
                  isPaused ? l10n.workoutPaused : l10n.thInProgress,
                  key: ValueKey(isPaused ? 'today_paused' : 'today_running'),
                  color: isPaused ? c.mu : c.acd,
                ),
              ),
              Text(
                l10n.thElapsed(minutes < 0 ? 0 : minutes),
                key: const ValueKey('today_elapsed'),
                style: AppText.counter.copyWith(color: c.mu),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(name, style: AppText.detailTitle.copyWith(color: c.tx)),
          if (sheets.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(
                  l10n.thExercisesOf(settled, sheets.length),
                  style: AppText.bodySm.copyWith(color: c.tx),
                ),
                if (progress.totalSets > 0)
                  Text(
                    l10n.thSetsOf(progress.doneSets, progress.totalSets),
                    style: muted,
                  )
                else if (progress.cardio case final cardio?)
                  Text(cardioDoneText(l10n, cardio), style: muted),
              ],
            ),
            const SizedBox(height: 8),
            ProgressBar(progress.fraction, height: 8),
          ],
          if (next != null && !isCompactHero(context)) ...[
            const SizedBox(height: 14),
            Text(l10n.thNext, style: muted),
            Text(
              view?.exercises[next.exerciseId]?.name ?? l10n.unknownExercise,
              key: const ValueKey('today_next_exercise'),
              style: AppText.cardTitle.copyWith(color: c.tx),
            ),
            if (next.slot case final slot?)
              EffortShown(
                isShown: view?.tracksEffort ?? true,
                child: SlotSummaryText(slot, style: muted),
              ),
          ],
          const SizedBox(height: 18),
          HeroPrimaryButton(
            key: const ValueKey('today_continue'),
            label: l10n.continueWorkout,
            plays: false,
            onPressed: _continue,
          ),
        ],
      ),
    );
  }
}

/// Ends the workout in progress after asking: what was logged is kept and
/// its summary opens, as from the workout's own screen.
Future<void> endWorkoutInProgress(
  BuildContext context,
  WidgetRef ref,
  String workoutId,
) async {
  final l10n = AppLocalizations.of(context);
  final view = await ref.read(workoutProvider(workoutId).future);
  if (!context.mounted) return;
  final ends = await confirmAction(
    context,
    title: l10n.thEndTitle,
    body: l10n.thEndBody,
    confirmLabel: l10n.thEndConfirm,
  );
  if (!ends || !context.mounted) return;
  await showWorkoutSummary(
    context,
    ref,
    workoutId: workoutId,
    view: view,
    isFinishing: true,
  );
  ref.read(runControllerProvider).refresh();
}
