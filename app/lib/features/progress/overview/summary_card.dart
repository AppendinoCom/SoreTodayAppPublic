import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../domain/stats/progress_summary.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../body_weight/body_weight.dart';
import '../../common/formatting.dart';
import '../../program/program.dart';
import '../progress_providers.dart';
import 'mini_charts.dart';
import 'summary_text.dart';

/// The top of the overview: the headline answer for the lifter's goal,
/// three figures and the training days of the last eight weeks.
class SummaryCard extends ConsumerWidget {
  const SummaryCard({required this.summary, this.streak = 0, super.key});

  final ProgressSummary summary;

  /// Weeks in a row with training, up to this one.
  final int streak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final caution = isCaution(summary.verdict);
    return SurfaceCard(
      key: const Key('progress_summary'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(l10n.pgLastFourWeeks),
          const SizedBox(height: 6),
          Text(
            summaryHeadline(l10n, summary.verdict),
            key: const Key('progress_headline'),
            style: AppText.screenTitle.copyWith(
              color: caution ? c.am : c.tx,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            summaryBody(
              l10n,
              summary,
              goal: ref.watch(progressGoalProvider),
              muscles: ref.watch(summaryMusclesProvider) ?? const [],
              unit: unit,
            ),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final figure in summary.figures)
                Expanded(
                  child: _Figure(figure: figure, unit: unit),
                ),
            ],
          ),
          Divider(height: 28, color: c.divider),
          _WeeksRow(summary: summary, streak: streak),
        ],
      ),
    );
  }
}

class _WeeksRow extends StatelessWidget {
  const _WeeksRow({required this.summary, required this.streak});

  final ProgressSummary summary;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.pvWeeklyTitle,
                style: AppText.cardTitleSm.copyWith(color: c.tx),
              ),
              Text(
                streak > 1 ? l10n.pvWeeklyStreak(streak) : l10n.pvWeeklySub,
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        MiniBars(
          values: [for (final week in summary.weeks) week.value],
          color: c.ac,
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.figure, required this.unit});

  final SummaryFigure figure;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final delta = _delta(l10n, figure);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: _value(l10n, figure, unit),
                style: AppText.counter.copyWith(color: c.tx),
              ),
              if (delta != null)
                TextSpan(
                  text: ' ${delta.text}',
                  style: AppText.secondary.copyWith(
                    color: delta.up ? c.gr : c.mu,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          _label(l10n, figure),
          style: AppText.caption.copyWith(color: c.mu),
        ),
      ],
    );
  }
}

String _value(AppLocalizations l10n, SummaryFigure f, WeightUnit unit) =>
    switch (f.kind) {
      SummaryFigureKind.bodyWeight => bodyWeightLabel(l10n, unit, f.value),
      SummaryFigureKind.weightPerWeek => weightChangeLabel(l10n, unit, f.value),
      _ => formatNumber(f.value.round(), l10n.localeName),
    };

String _label(AppLocalizations l10n, SummaryFigure f) => switch (f.kind) {
  SummaryFigureKind.workouts => l10n.pvFigWorkouts(f.value.round()),
  SummaryFigureKind.hardSets => l10n.pvFigHardSets,
  SummaryFigureKind.records => l10n.pvFigRecords(f.value.round()),
  SummaryFigureKind.bodyWeight => l10n.pvFigBodyWeight,
  SummaryFigureKind.weightPerWeek => l10n.pvFigPerWeek,
};

/// The change against the four weeks before: a count for workouts, a
/// share for sets; nothing when there is nothing to compare or no change.
({String text, bool up})? _delta(AppLocalizations l10n, SummaryFigure f) {
  final previous = f.previous;
  if (previous == null || previous == 0 || previous == f.value) return null;
  final difference = f.value - previous;
  final sign = difference > 0 ? '+' : '−';
  final text = f.kind == SummaryFigureKind.hardSets
      ? '$sign${(difference.abs() / previous * 100).round()}%'
      : '$sign${formatNumber(difference.abs().round(), l10n.localeName)}';
  return (text: text, up: difference > 0);
}
