import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/analysis/plan_analysis.dart';
import '../../common/sentence_case.dart';
import '../run_widgets.dart';
import 'analysis_parts.dart';
import 'analysis_text.dart';
import '../../../l10n/plan_texts_delegate.dart';

/// Pushing against pulling and knee against hip work, each a pair of bars
/// with the guideline range under it.
class BalancePairs extends StatelessWidget {
  const BalancePairs({required this.week, required this.words, super.key});

  final WeekAnalysis week;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final l10n = words.l10n;
    final tally = week.tally;
    return Column(
      children: [
        _Pair(
          kind: CheckKind.pushPullBalance,
          labels: (l10n.anBalancePush, l10n.anBalancePull),
          sets: balanceSets(tally, pushPullSideOf, BalanceSide.push),
          guideline: pushPullGuideline,
          week: week,
          words: words,
        ),
        const SizedBox(height: 18),
        _Pair(
          kind: CheckKind.quadHingeBalance,
          labels: (l10n.anBalanceKnee, l10n.anBalanceHip),
          sets: balanceSets(tally, quadHingeSideOf, BalanceSide.quad),
          guideline: quadHingeGuideline,
          week: week,
          words: words,
        ),
      ],
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({
    required this.kind,
    required this.labels,
    required this.sets,
    required this.guideline,
    required this.week,
    required this.words,
  });

  final CheckKind kind;
  final (String, String) labels;
  final (double, double) sets;
  final Band guideline;
  final WeekAnalysis week;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final status = week.summary.statuses[kind] ?? CheckStatus.onTarget;
    final color = statusColors(context, status).$1;
    final (first, second) = sets;
    final scale = (first > second ? first : second) * 1.1;
    Widget row(String label, double value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(label, style: AppText.secondary.copyWith(color: c.tx)),
          ),
          Expanded(
            child: BandBar(value: value, scale: scale, color: color),
          ),
          SizedBox(
            width: 40,
            child: Text(
              words.number(value),
              textAlign: TextAlign.right,
              style: AppText.counter.copyWith(color: c.tx),
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(labels.$1, first),
        row(labels.$2, second),
        const SizedBox(height: 4),
        Text(
          words.l10n.anBalanceRange(
            words.ratio(guideline.min ?? 0),
            words.ratio(guideline.max ?? 0),
            words.l10n.inSentence(labels.$1),
            words.l10n.inSentence(labels.$2),
          ),
          style: AppText.caption.copyWith(color: c.mu),
        ),
      ],
    );
  }
}

/// The six basic movements with their sets, those missing marked; and the
/// exercises left out because they are not sorted by movement.
class PatternList extends StatelessWidget {
  const PatternList({required this.week, required this.words, super.key});

  final WeekAnalysis week;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final sets = patternSets(week.tally);
    final unclassified = week.tally.unclassified;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final pattern in MovementPattern.values)
              TagPill(
                sets[pattern]! > 0
                    ? '${words.pattern(pattern)} · '
                          '${words.number(sets[pattern]!)}'
                    : '${words.pattern(pattern)} · '
                          '${words.l10n.anPatternMissing}',
                color: sets[pattern]! > 0 ? c.tx : c.am,
                tint: sets[pattern]! > 0 ? c.seg : c.aml,
              ),
          ],
        ),
        if (unclassified.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            words.l10n.anNotClassified(
              unclassified
                  .map((s) => s.exercise?.name ?? s.exerciseId)
                  .join(', '),
            ),
            key: const Key('analysis_not_classified'),
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ],
      ],
    );
  }
}

/// The share of heavy, moderate and light sets as one split bar.
class RepMixBar extends StatelessWidget {
  const RepMixBar({required this.week, required this.words, super.key});

  final WeekAnalysis week;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = words.l10n;
    final mix = repMixOf(week.tally.slots);
    final parts = [
      (RepBand.heavy, l10n.anRepsHeavy, c.ac),
      (RepBand.moderate, l10n.anRepsModerate, c.ac.withValues(alpha: 0.55)),
      (RepBand.light, l10n.anRepsLight, c.ac.withValues(alpha: 0.25)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            key: const Key('analysis_rep_bar'),
            height: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mix.total == 0) Expanded(child: ColoredBox(color: c.seg)),
                for (final (band, _, color) in parts)
                  if (mix.shareOf(band) > 0)
                    Expanded(
                      flex: (mix.shareOf(band) * 1000).round(),
                      child: ColoredBox(color: color),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            for (final (band, label, color) in parts)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 5),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Text(
                    '$label · ${words.percent(mix.shareOf(band))}%',
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Each day's estimated minutes against the lifter's time for a session.
class SessionTimes extends StatelessWidget {
  const SessionTimes({required this.week, required this.words, super.key});

  final WeekAnalysis week;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final budget = words.check.settings.sessionMinutes?.toDouble();
    final longest = week.tally.days.fold(
      0.0,
      (m, d) => d.minutes > m ? d.minutes.toDouble() : m,
    );
    final scale = ((budget ?? 0) > longest ? budget! : longest) * 1.15;
    CheckStatus statusOf(String dayId) => worstOf([
      for (final f in week.findings)
        if (f.kind == CheckKind.sessionTime && f.dayId == dayId) f.status,
    ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final day in week.tally.days)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(
                    words.l10n.plan(day.day.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(color: c.tx),
                  ),
                ),
                Expanded(
                  child: BandBar(
                    value: day.minutes.toDouble(),
                    scale: scale,
                    band: budget == null ? null : Band(0, budget),
                    color: budget == null
                        ? c.ac
                        : statusColors(context, statusOf(day.day.id)).$1,
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: Text(
                    words.minutes(day.minutes),
                    textAlign: TextAlign.right,
                    style: AppText.counter.copyWith(color: c.tx),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        Text(
          budget == null
              ? words.l10n.anTimeNoBudget
              : words.l10n.anTimeBudget('${budget.round()}'),
          style: AppText.caption.copyWith(color: c.mu),
        ),
      ],
    );
  }
}
