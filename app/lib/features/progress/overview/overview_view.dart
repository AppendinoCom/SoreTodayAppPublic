import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/history_providers.dart';
import '../../../domain/stats/progress_layout.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../history/history_log_view.dart';
import '../../history/history_model.dart';
import '../../program/run_widgets.dart';
import '../progress_providers.dart';
import 'group_cards.dart';
import 'more_section.dart';
import 'summary_card.dart';

/// The Overview of Progress: the summary that answers "am I
/// progressing?", the groups in the order the goal asks for, then more.
/// Before the first workout, what will show and the body group.
class ProgressOverview extends ConsumerWidget {
  const ProgressOverview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(historyEntriesProvider);
    return entries.when(
      skipLoadingOnReload: true,
      data: (entries) => _list(context, ref, entries),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          LoadFailed(onRetry: () => ref.invalidate(trainingLogProvider)),
    );
  }

  Widget _list(
    BuildContext context,
    WidgetRef ref,
    List<HistoryEntry> entries,
  ) {
    final workouts = [for (final e in entries) e.workout];
    final summary = ref.watch(progressSummaryProvider);
    final goal = ref.watch(progressGoalProvider);
    final groups = entries.isEmpty
        ? const [ProgressGroup.body]
        : progressGroupsFor(goal);
    return ListView(
      key: ValueKey('progress_${goal?.name ?? 'none'}'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28).underBars(context),
      children: [
        if (entries.isEmpty)
          const _FirstRun()
        else if (summary != null)
          SummaryCard(
            summary: summary,
            streak: consistencyOfLog(context, ref, entries).weekStreak,
          ),
        for (final group in groups) ...[
          const SizedBox(height: 12),
          ProgressGroupCard(group: group, workouts: workouts),
        ],
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 28),
          ProgressMore(entries: entries),
        ],
      ],
    );
  }
}

/// Before the first workout: what Progress will show, and a way to
/// start.
class _FirstRun extends StatelessWidget {
  const _FirstRun();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SurfaceCard(
      key: const Key('progress_first_run'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            IconTile(
              Icons.insights_rounded,
              color: c.ac,
              tint: c.acl,
              size: 56,
            ),
            const SizedBox(height: 14),
            Text(
              l10n.pvFirstTitle,
              textAlign: TextAlign.center,
              style: AppText.cardTitle.copyWith(color: c.tx, fontSize: 20),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.pvFirstBody,
              textAlign: TextAlign.center,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                key: const ValueKey('progress_empty_start'),
                onPressed: () => context.go(todayRoute),
                child: Text(l10n.pvFirstAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
