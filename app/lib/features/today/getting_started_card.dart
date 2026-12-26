import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/gym_providers.dart';
import '../../data/onboarding_providers.dart';
import '../../data/providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/onboarding/getting_started.dart';
import '../../domain/onboarding/onboarding_profile.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';

/// The "Get started" list as far as the lifter has come; `null` while
/// what it depends on is still loading.
final gettingStartedProvider = Provider<GettingStarted?>((ref) {
  final gyms = ref.watch(gymsProvider).value;
  final routines = ref.watch(routinesProvider).value;
  final run = ref.watch(runStateProvider);
  final profile = ref.watch(onboardingProfileProvider).value;
  final finished = ref.watch(_hasFinishedProvider).value;
  if (gyms == null || routines == null || profile == null) return null;
  if (finished == null || !run.hasValue) return null;
  return GettingStarted.of(
    GettingStartedFacts(
      hasGym: gyms.isNotEmpty,
      hasPlan: routines.isNotEmpty || run.value != null,
      historySettled: profile.historySource != null,
      hasFinishedWorkout: finished,
    ),
  );
});

/// Whether Today shows the "Get started" list.
final gettingStartedVisibleProvider = Provider<bool>((ref) {
  final list = ref.watch(gettingStartedProvider);
  final profile = ref.watch(onboardingProfileProvider).value;
  if (list == null || profile == null) return false;
  return list.isVisible(isDismissed: profile.isChecklistDismissed);
});

final _hasFinishedProvider = StreamProvider<bool>((ref) async* {
  final programs = ref.watch(programRepositoryProvider);
  yield await programs.latestFinishedWorkout() != null;
  await for (final _ in ref.watch(workoutRepositoryProvider).changes()) {
    yield await programs.latestFinishedWorkout() != null;
  }
});

/// The first things to do, each a tap away, ticked off as they are done.
/// Gone once all are done or the lifter hides it.
class GettingStartedCard extends ConsumerWidget {
  const GettingStartedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final list = ref.watch(gettingStartedProvider);
    if (list == null || !ref.watch(gettingStartedVisibleProvider)) {
      return const SizedBox.shrink();
    }
    final next = list.nextTask;
    return SurfaceCard(
      key: const ValueKey('getting_started'),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.gsTitle,
                      style: AppText.section.copyWith(color: c.tx),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.gsProgress(list.doneCount, list.items.length),
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const ValueKey('gs_hide'),
                onPressed: () => ref
                    .read(onboardingProfileProvider.notifier)
                    .setAll({OnboardingProfile.keyChecklistDismissed: true}),
                child: Text(l10n.gsHide),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: list.doneCount / list.items.length,
              minHeight: 4,
              color: c.ac,
              backgroundColor: c.bd,
            ),
          ),
          const SizedBox(height: 6),
          for (final item in list.items)
            _TaskRow(item: item, isNext: item.task == next),
        ],
      ),
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.item, required this.isNext});

  final GettingStartedItem item;
  final bool isNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final (title, hint) = switch (item.task) {
      GettingStartedTask.setUpGym => (l10n.gsGym, l10n.gsGymHint),
      GettingStartedTask.pickPlan => (l10n.gsPlan, l10n.gsPlanHint),
      GettingStartedTask.importHistory => (l10n.gsImport, l10n.gsImportHint),
      GettingStartedTask.firstWorkout => (l10n.gsWorkout, l10n.gsWorkoutHint),
    };
    final done = item.isDone;
    return Semantics(
      checked: done,
      child: InkWell(
        key: ValueKey('gs_${item.task.name}'),
        borderRadius: BorderRadius.circular(AppRadii.option),
        onTap: done ? null : () => _open(context, ref),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
            child: Row(
              children: [
                _Tick(isDone: done, isNext: isNext),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.cardTitleSm.copyWith(
                          color: done ? c.mu : c.tx,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: c.mu,
                        ),
                      ),
                      if (!done) ...[
                        const SizedBox(height: 2),
                        Text(
                          hint,
                          style: AppText.secondary.copyWith(color: c.mu),
                        ),
                      ],
                    ],
                  ),
                ),
                if (done)
                  Text(
                    l10n.gsDone,
                    style: AppText.caption.copyWith(color: c.gr),
                  )
                else
                  Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    switch (item.task) {
      case GettingStartedTask.setUpGym:
        final hasGyms = (ref.read(gymsProvider).value ?? const []).isNotEmpty;
        await context.push(hasGyms ? gymsRoute : gymEditorRoute());
      case GettingStartedTask.pickPlan:
        showPlans(context, ref, PlansSegment.templates);
      case GettingStartedTask.importHistory:
        await context.push(importSourcesRoute);
      case GettingStartedTask.firstWorkout:
        await startFreeWorkout(context, ref);
    }
  }
}

/// A round tick: filled when done, ringed in the accent for the next.
class _Tick extends StatelessWidget {
  const _Tick({required this.isDone, required this.isNext});

  final bool isDone;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone ? c.gr : Colors.transparent,
        border: isDone
            ? null
            : Border.all(color: isNext ? c.ac : c.bds, width: 2),
      ),
      child: isDone
          ? Icon(Icons.check_rounded, size: 16, color: c.onAccent)
          : null,
    );
  }
}
