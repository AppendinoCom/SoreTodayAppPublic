import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/sleep_day.dart';
import '../../../domain/wellness/sleep_rules.dart';
import '../../../domain/wellness/wellness_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import 'sleep_text.dart';

/// The seven contributors of a measured night with their points, the sum
/// written out, and the parts left out with the reason (§2.1).
class MeasuredContributors extends StatelessWidget {
  const MeasuredContributors({
    required this.sleep,
    required this.score,
    required this.night,
    required this.stored,
    super.key,
  });

  final SleepDay sleep;
  final SleepScore score;
  final NightSleep night;

  /// The stored day, for the heart rates of the dip.
  final WellnessDay? stored;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatsCard(
      key: const Key('sleep_contributors'),
      child: Column(
        children: [
          for (final part in score.parts)
            ContributorRow(
              name: sleepPartName(l10n, part.part),
              weight: weightText(l10n, part.weight),
              value: _value(context, part.part),
              points: part.points,
            ),
          SumRow(
            shares: [for (final part in score.parts) part.share],
            exact: score.exact,
            score: score.score,
            decimals: 1,
          ),
        ],
      ),
    );
  }

  String _value(BuildContext context, SleepPart part) {
    final l10n = AppLocalizations.of(context);
    String m(num minutes) => minutesText(l10n, minutes);
    final needed = sleep.needed.minutes;
    return switch (part) {
      SleepPart.timeAsleep => l10n.slOfNeeded(
        m(night.asleepMinutes),
        m(needed),
      ),
      SleepPart.efficiency => l10n.slEfficiencyValue(
        (100 * night.asleepMinutes / night.inBedMinutes).round(),
      ),
      SleepPart.continuity => l10n.slAwakenings(night.awakenings),
      SleepPart.deep => l10n.slOf(
        m(night.deepMinutes ?? 0),
        m(sleep.deepTarget),
      ),
      SleepPart.rem => l10n.slOf(m(night.remMinutes ?? 0), m(sleep.remTarget)),
      SleepPart.heartRateDip => l10n.slDipValue(
        (100 * (heartRateDip(stored?.dayHr, stored?.nightHr) ?? 0)).round(),
        (stored?.dayHr ?? 0).round(),
        (stored?.nightHr ?? 0).round(),
      ),
      SleepPart.bedtime => bedtimeLine(
        context,
        l10n.slAsleepAt(minuteText(context, sleep.night!.bedtimeMinute)),
        sleep,
      ),
    };
  }
}

/// `Asleep at 11:24 pm, 20 min after your usual 11:04 pm`, from [at].
String bedtimeLine(BuildContext context, String at, SleepDay sleep) {
  final l10n = AppLocalizations.of(context);
  final usual = sleep.usualBedtime;
  final night = sleep.night;
  if (usual == null || night == null) return l10n.slNoUsualBedtime(at);
  final deviation = sleep.bedtimeDeviation!;
  final usualText = minuteText(context, usual);
  if (deviation == 0) return l10n.slAtUsual(at, usualText);
  // After the usual time when the shorter way round runs forward.
  final after = (night.bedtimeMinute - usual) % (24 * 60) < 12 * 60;
  return after
      ? l10n.slAfterUsual(at, deviation, usualText)
      : l10n.slBeforeUsual(at, deviation, usualText);
}

/// Why parts of a measured night were left out, one line a reason, and
/// that the rest count for more.
class MissingPartsNote extends StatelessWidget {
  const MissingPartsNote({required this.missing, super.key});

  final Map<SleepPart, SleepPartMissing> missing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final reasons = missing.values.toSet();
    return StatsCard(
      key: const Key('sleep_missing_parts'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 20, color: c.mu),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              [
                for (final reason in SleepPartMissing.values)
                  if (reasons.contains(reason))
                    switch (reason) {
                      SleepPartMissing.noStages => l10n.slMissingStages,
                      SleepPartMissing.noDayHeartRate => l10n.slMissingDip,
                      SleepPartMissing.fewNights => l10n.slMissingBedtime,
                    },
                l10n.slMissingRest,
              ].join(' '),
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ),
        ],
      ),
    );
  }
}

/// The three parts of a logged night (§2.5) with their points and the sum.
class LoggedContributors extends StatelessWidget {
  const LoggedContributors({
    required this.sleep,
    required this.score,
    required this.night,
    super.key,
  });

  final SleepDay sleep;
  final LoggedSleepScore score;
  final LoggedNight night;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatsCard(
      key: const Key('sleep_contributors'),
      child: Column(
        children: [
          ContributorRow(
            name: l10n.slTimeAsleep,
            weight: weightText(l10n, 100 * SleepRules.loggedTimeWeight),
            value: l10n.slInBedOfNeeded(
              minutesText(l10n, night.asleepMinutes),
              minutesText(l10n, sleep.needed.minutes),
            ),
            points: 100 * score.time,
          ),
          ContributorRow(
            name: l10n.slQuality,
            weight: weightText(l10n, 100 * SleepRules.loggedQualityWeight),
            value: l10n.slYouSaid(night.quality ?? 0),
            points: 100 * score.quality,
          ),
          ContributorRow(
            name: l10n.slBedtime,
            weight: weightText(l10n, 100 * SleepRules.loggedBedtimeWeight),
            value: bedtimeLine(
              context,
              l10n.slInBedAt(minuteText(context, night.bedtimeMinute)),
              sleep,
            ),
            points: 100 * score.bedtime,
          ),
          SumRow(
            shares: [score.timeShare, score.qualityShare, score.bedtimeShare],
            exact: score.exact,
            score: score.score,
            decimals: 2,
          ),
        ],
      ),
    );
  }
}

/// One contributor: name, weight, points, what it was made of, a bar.
class ContributorRow extends StatelessWidget {
  const ContributorRow({
    required this.name,
    required this.weight,
    required this.value,
    required this.points,
    super.key,
  });

  final String name;
  final String weight;
  final String value;
  final double points;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: name),
                      TextSpan(
                        text: '  $weight',
                        style: AppText.caption.copyWith(color: c.mu),
                      ),
                    ],
                  ),
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${points.round()}',
                style: AppText.cardTitle.copyWith(color: c.tx),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(value, style: AppText.secondary.copyWith(color: c.mu)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (points / 100).clamp(0, 1).toDouble(),
              minHeight: 6,
              color: c.pu,
              backgroundColor: c.seg,
            ),
          ),
        ],
      ),
    );
  }
}

/// The sum of the parts written out: `24.0 + 12.7 + … = 86.8`, `= 87`.
class SumRow extends StatelessWidget {
  const SumRow({
    required this.shares,
    required this.exact,
    required this.score,
    required this.decimals,
    super.key,
  });

  final List<double> shares;
  final double exact;
  final int score;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    String n(double v) => shareText(l10n, v, decimals: decimals);
    return Column(
      children: [
        Divider(height: 12, color: c.divider),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                '${shares.map(n).join(' + ')} = ${n(exact)}',
                key: const Key('sleep_sum'),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
            const SizedBox(width: 12),
            Text('= $score', style: AppText.cardTitle.copyWith(color: c.tx)),
          ],
        ),
      ],
    );
  }
}
