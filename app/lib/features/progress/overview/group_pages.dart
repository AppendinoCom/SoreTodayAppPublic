import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/stats/progress_layout.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../body_weight/body_weight.dart';
import '../../cardio/cardio.dart';
import '../../common/glass/glass.dart';
import '../../common/stats/stats_widgets.dart';
import '../../history/history_log_view.dart';
import '../../history/history_model.dart';
import '../../history/history_progress_view.dart';
import '../../history/insights/insight_cards.dart';
import '../body_trend_cards.dart';
import '../muscle_progress_card.dart';
import '../progress_providers.dart';
import '../progress_text.dart';
import '../strength_cards.dart';

/// The page of one overview group: the detail cards the Progress tab
/// always had, gathered by what they answer.
class ProgressGroupPage extends ConsumerWidget {
  const ProgressGroupPage({required this.group, super.key});

  final ProgressGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(historyEntriesProvider).value ?? const [];
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(groupTitle(l10n, group))),
      body: Builder(
        builder: (context) {
          final cards = _cards(context, ref, entries);
          final strength = group == ProgressGroup.strength;
          final scroll = CustomScrollView(
            key: Key('progress_page_${group.name}'),
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top + (strength ? 0 : 8),
                ),
              ),
              if (strength)
                PinnedFilterBar(
                  key: const Key('progress_range_bar'),
                  resetKey: ref.watch(progressRangeProvider),
                  child: const _RangePicker(),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  2,
                  16,
                  28,
                ).underBottomBar(context),
                sliver: SliverList.list(
                  children: [
                    for (final (index, card) in cards.indexed) ...[
                      if (index > 0) const SizedBox(height: 10),
                      card,
                    ],
                  ],
                ),
              ),
              if (strength) const PinnedBarRoom(),
            ],
          );
          // Pull to read the body from the health store again.
          return group == ProgressGroup.body
              ? HealthBodyRefreshable(
                  edgeOffset: MediaQuery.paddingOf(context).top,
                  child: scroll,
                )
              : scroll;
        },
      ),
    );
  }

  List<Widget> _cards(
    BuildContext context,
    WidgetRef ref,
    List<HistoryEntry> entries,
  ) {
    final workouts = [for (final e in entries) e.workout];
    final now = ref.watch(clockProvider)();
    final firstWeekday = firstWeekdayOf(context);
    return switch (group) {
      ProgressGroup.strength => [
        const MuscleProgressCard(),
        const KeyLiftsCard(),
        const StrengthKeptCard(),
        const VolumeRangeCard(),
        const MuscleVolumeCard(),
        WeeklyVolumeChart(
          workouts: workouts,
          now: now,
          unit: (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit,
          firstWeekday: firstWeekday,
        ),
      ],
      ProgressGroup.body => const [
        WeightTrendCard(),
        BodyFatCard(),
        BodyWeightCard(),
        HealthBodyFootnote(),
      ],
      ProgressGroup.cardio => [
        const CardioHistoryCard(),
        const ActivityCard(),
        TrainingStatTiles(
          workouts: workouts,
          consistency: consistencyOfLog(context, ref, entries),
        ),
        ConsistencyChart(
          workouts: workouts,
          now: now,
          firstWeekday: firstWeekday,
        ),
      ],
    };
  }
}

String groupTitle(AppLocalizations l10n, ProgressGroup group) =>
    switch (group) {
      ProgressGroup.strength => l10n.pvStrength,
      ProgressGroup.body => l10n.pvBody,
      ProgressGroup.cardio => l10n.pvCardio,
    };

/// How far back the Strength page reads.
class _RangePicker extends ConsumerWidget {
  const _RangePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SegmentedPicker<ProgressRange>(
      key: const Key('progress_range'),
      values: ProgressRange.values,
      selected: ref.watch(progressRangeProvider),
      onChanged: ref.read(progressRangeProvider.notifier).set,
      labelOf: (range) => rangeLabel(l10n, range),
    );
  }
}
