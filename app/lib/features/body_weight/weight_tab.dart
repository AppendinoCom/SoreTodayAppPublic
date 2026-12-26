import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/body_weight_providers.dart';
import '../../data/health/health_body_importer.dart';
import '../../data/health/health_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/body_weight/body_weight.dart';
import '../../domain/body_weight/chart_range.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'body_weight_text.dart';
import 'composition_card.dart';
import 'health_body_refresh.dart';
import 'health_body_widgets.dart';
import 'weigh_in_sheet.dart';
import 'day_value_chart.dart';
import '../common/glass/glass.dart';
import '../common/stats/stats_widgets.dart';
import '../common/notice/notice.dart';

/// The colour of a change: green toward the goal, amber away from it.
Color trendColor(AppPalette c, WeightTrend trend) => switch (trend) {
  WeightTrend.toward => c.gr,
  WeightTrend.away => c.am,
  WeightTrend.neutral => c.mu,
};

/// The weight tab of the Body screen: the latest weigh-in and the goal,
/// the chart, and every weigh-in to change or delete.
class WeightTab extends ConsumerWidget {
  const WeightTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weighIns = ref.watch(weighInsProvider);
    return weighIns.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          LoadFailed(onRetry: () => ref.invalidate(weighInsProvider)),
      data: (weighIns) => _Body(weighIns: weighIns),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.weighIns});

  final List<WeighIn> weighIns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final unit = prefs.weightUnit;
    final goal = prefs.bodyWeightGoal;
    final changes = weighInChanges(weighIns, goal: goal);
    final today = CalendarDay.of(ref.watch(clockProvider)());
    return HealthBodyRefreshable(
      edgeOffset: MediaQuery.paddingOf(context).top,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28).underBars(context),
        children: [
          _Summary(weighIns: weighIns, goal: goal),
          if (ref.watch(healthBodyReadingProvider).value ==
              HealthBodyReading.on)
            const HealthBodyNote(),
          const SizedBox(height: 12),
          if (weighIns.length >= 2)
            _ChartCard(weighIns: weighIns, unit: unit, goal: goal, today: today)
          else if (weighIns.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.bodyChartNeedsTwo,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
          const CompositionCard(),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
            child: Text(
              l10n.bodyHistory,
              style: AppText.section.copyWith(color: c.tx),
            ),
          ),
          if (weighIns.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.bodyEmpty,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
            )
          else
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (index, change) in changes.reversed.indexed) ...[
                    if (index > 0)
                      Divider(height: 1, indent: 16, color: c.divider),
                    _WeighInRow(change: change, today: today),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The weight chart over a range picked above it (1M to All).
class _ChartCard extends StatefulWidget {
  const _ChartCard({
    required this.weighIns,
    required this.unit,
    required this.goal,
    required this.today,
  });

  final List<WeighIn> weighIns;
  final WeightUnit unit;
  final double? goal;
  final CalendarDay today;

  @override
  State<_ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<_ChartCard> {
  var _range = ChartRange.threeMonths;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = widget.unit;
    final goal = widget.goal;
    final shown = _range.pick(widget.weighIns, (w) => w.day, widget.today);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedPicker<ChartRange>(
            key: const Key('body_chart_range'),
            values: ChartRange.values,
            selected: _range,
            keyOf: (range) => Key('body_range_${range.name}'),
            labelOf: (range) => chartRangeText(l10n, range),
            onChanged: (range) => setState(() => _range = range),
          ),
          const SizedBox(height: 14),
          if (shown.length >= 2)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: DayValueChart(
                points: [
                  for (final weighIn in shown)
                    (weighIn.day, unit.fromKg(weighIn.kilograms)),
                ],
                goal: goal == null ? null : unit.fromKg(goal),
                formatValue: (value) =>
                    bodyWeightLabel(l10n, unit, unit.toKg(value)),
              ),
            )
          else
            Padding(
              key: const Key('body_chart_too_few'),
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
              child: Text(
                l10n.bodyChartRangeTooFew,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
        ],
      ),
    );
  }
}

/// The latest weight, what is left to the goal, and the way to log.
class _Summary extends ConsumerWidget {
  const _Summary({required this.weighIns, required this.goal});

  final List<WeighIn> weighIns;
  final double? goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final latest = weighIns.lastOrNull;
    final left = toGoal(weighIns, goal);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Eyebrow(l10n.bodyLatest),
          const SizedBox(height: 6),
          Text(
            latest == null
                ? '–'
                : bodyWeightLabel(l10n, unit, latest.kilograms),
            style: AppText.big.copyWith(color: c.tx),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () => showGoalSheet(context),
            borderRadius: BorderRadius.circular(AppRadii.field),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, size: 16, color: c.am),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _goalText(l10n, unit, left),
                      style: AppText.secondary.copyWith(color: c.mu),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // The store first when it can be read, typing second.
          if (offersHealth(ref.watch(healthBodyReadingProvider).value)) ...[
            const HealthBodyOffer(),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('body_log'),
              onPressed: () => showWeighInSheet(context),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(l10n.bodyLog),
            ),
          ] else
            FilledButton.icon(
              key: const Key('body_log'),
              onPressed: () => showWeighInSheet(context),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(l10n.bodyLog),
            ),
        ],
      ),
    );
  }

  String _goalText(AppLocalizations l10n, WeightUnit unit, double? left) {
    final goal = this.goal;
    if (goal == null) return l10n.bodyGoalNone;
    final goalLabel = bodyWeightLabel(l10n, unit, goal);
    if (left == null) return l10n.bodyGoalIs(goalLabel);
    if (left.abs() < weightChangeTolerance) {
      return '${l10n.bodyGoalIs(goalLabel)} · ${l10n.bodyGoalReached}';
    }
    return '${l10n.bodyGoalIs(goalLabel)} · '
        '${l10n.bodyGoalLeft(bodyWeightLabel(l10n, unit, left.abs()))}';
  }
}

class _WeighInRow extends ConsumerWidget {
  const _WeighInRow({required this.change, required this.today});

  final WeighInChange change;
  final CalendarDay today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final weighIn = change.weighIn;
    final delta = change.change;
    return InkWell(
      key: Key('weigh_in_${weighIn.day}'),
      onTap: () => _edit(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weighInDay(l10n, weighIn.day, today),
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                  if (weighIn.isFromHealth) const FromHealthMark(),
                ],
              ),
            ),
            if (delta != null) ...[
              Text(
                weightChangeLabel(l10n, unit, delta),
                style: AppText.secondary.copyWith(
                  color: trendColor(c, change.trend),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 14),
            ],
            Text(
              bodyWeightLabel(l10n, unit, weighIn.kilograms),
              style: AppText.cardTitleSm.copyWith(color: c.tx),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final repository = ref.read(bodyWeightRepositoryProvider);
    final weighIn = change.weighIn;
    final deleted = await showWeighInSheet(context, weighIn: weighIn);
    if (deleted != true) return;
    notices.undo(l10n.bodyDeleted, onUndo: () => repository.save(weighIn));
  }
}
