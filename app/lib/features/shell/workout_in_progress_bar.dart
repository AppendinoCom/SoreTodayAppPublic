import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/settings/app_focus.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/glass/glass.dart';
import '../program/run_state.dart';
import '../today/today_hero_provider.dart';
import '../workout/watch/watch_state_provider.dart';
import '../workout/workout_controller.dart';
import 'floating_tab_bar.dart';

/// The workout left running on the phone (of a program day or free), as
/// the watch and the lock screen know it; `null` when none is. Looked up
/// again whenever a workout changes.
final workoutInProgressIdProvider = StreamProvider.autoDispose<String?>((
  ref,
) async* {
  ref.watch(dataEpochProvider);
  final workouts = ref.watch(workoutRepositoryProvider);
  final clock = ref.watch(clockProvider);
  Future<String?> find() =>
      workouts.latestOpenWorkoutId(since: clock().subtract(watchOpenWindow));
  yield await find();
  await for (final _ in workouts.changes()) {
    yield await find();
  }
});

/// Back in the foreground, the workout in progress is looked up again for
/// the bar, the watch and the lock screen: its window may have closed
/// while the app slept.
void keepWorkoutInProgressCurrent(ProviderContainer container) {
  AppLifecycleListener(
    onResume: () => container
      ..invalidate(workoutInProgressIdProvider)
      ..invalidate(watchWorkoutIdsProvider),
  );
}

/// A card of glass floating above the tab bar while a workout runs in the background, so it is
/// never out of sight: its name and the way back into it.
class WorkoutInProgressBar extends ConsumerWidget {
  const WorkoutInProgressBar({
    this.onToday = false,
    this.isLowest = false,
    super.key,
  });

  /// Today is in front: when its card shows this workout, the bar would
  /// say it twice and is hidden.
  final bool onToday;

  /// No tab bar stands under it (the tabs are at the side): it keeps its
  /// own room above the home indicator.
  final bool isLowest;

  Future<void> _resume(BuildContext context, WidgetRef ref, String id) async {
    await GoRouter.of(context).push(workoutRoute(id));
    // Finishing it moves the program on.
    ref.read(runControllerProvider).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(workoutInProgressIdProvider).value;
    if (id == null) return const SizedBox.shrink();
    // Wellness focus hides the bar; its Today ends the workout instead
    // (docs/APP_FOCUS.md 3.2 and part 6).
    if (ref.watch(prefsProvider).value?.focus == AppFocus.wellness) {
      return const SizedBox.shrink();
    }
    if (onToday && ref.watch(todayHeroWorkoutIdProvider) == id) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final view = ref.watch(workoutProvider(id)).value;
    final name = view == null
        ? null
        : switch (view.name) {
            final name? => l10n.routineName(name),
            null => view.isFree ? l10n.rtFreeWorkout : null,
          };
    final isPaused = view?.workout.isPaused ?? false;
    return Padding(
      key: const Key('workout_in_progress_bar'),
      padding: EdgeInsets.fromLTRB(
        FloatingTabBar.sideMargin,
        0,
        FloatingTabBar.sideMargin,
        isLowest
            ? floatingBottomGap(
                MediaQuery.paddingOf(context).bottom,
                Theme.of(context).platform,
              )
            : 8,
      ),
      child: CentredBar(
        child: GlassSurface(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => _resume(context, ref, id),
              child: Semantics(
                button: true,
                hint: l10n.workoutInProgressBarHint,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  child: Row(
                    children: [
                      Icon(
                        isPaused
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                        key: Key(isPaused ? 'bar_paused' : 'bar_running'),
                        color: isPaused ? c.mu : c.am,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isPaused
                                  ? l10n.workoutPausedBarTitle
                                  : l10n.rtWorkoutInProgress,
                              style: AppText.caption.copyWith(color: c.mu),
                            ),
                            if (name != null)
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.cardTitle.copyWith(color: c.tx),
                              ),
                          ],
                        ),
                      ),
                      FilledButton(
                        // The theme's buttons span the width; this one sits in a row.
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        onPressed: () => _resume(context, ref, id),
                        child: Text(
                          isPaused
                              ? l10n.workoutPausedBarOpen
                              : l10n.workoutInProgressResume,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
