import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/body_weight_providers.dart';
import '../../data/health/health_body_importer.dart';
import '../../data/providers.dart';
import '../../domain/health/health_body.dart';
import '../../domain/health/health_body_summary.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/proposal_day.dart' show healthStoreName;
import 'body_weight_text.dart';
import 'health_body_refresh.dart';

/// Under the Health note: how the last read went and when it was, then
/// what the app holds from the store, in counts and days only (never a
/// value), so the lifter can tell what was read.
class HealthBodyStatus extends ConsumerWidget {
  const HealthBodyStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final store = healthStoreName(l10n);
    final now = ref.watch(clockProvider)();
    final refresh = ref.watch(healthBodyRefreshProvider);
    final lastRead = ref.watch(healthBodyLastReadProvider).value;
    final samples = ref.watch(healthBodySamplesProvider).value ?? const [];
    final style = AppText.caption.copyWith(color: c.mu);
    final status = refresh.running
        ? l10n.hbReadingNow(store)
        : [
            ?resultText(l10n, refresh.result, store),
            ?lastReadText(
              l10n,
              lastRead,
              now,
              failed: refresh.result?.outcome == BodyImportOutcome.failed,
            ),
          ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (status.isNotEmpty)
          Text(status, key: const Key('body_health_status'), style: style),
        if (samples.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            bodySummaryText(
              l10n,
              summarizeBodySamples(samples),
              CalendarDay.of(now),
              store,
            ),
            key: const Key('body_health_summary'),
            style: AppText.caption.copyWith(color: c.li),
          ),
        ],
      ],
    );
  }
}

/// How the lifter's last asked-for read went; `null` before one.
String? resultText(
  AppLocalizations l10n,
  BodyImportResult? result,
  String store,
) => switch (result?.outcome) {
  null || BodyImportOutcome.off => null,
  BodyImportOutcome.failed => l10n.hbReadFailed(store),
  BodyImportOutcome.nothingNew => l10n.hbReadNothingNew(store),
  BodyImportOutcome.updated =>
    result!.added == 0 ? null : l10n.hbReadNew(result.added),
};

/// `Updated just now`, `Last read 5 min ago`, `Last read 3 h ago`,
/// `Last read Dec 8`; `null` before the first read. Right after a [failed]
/// read it never says "Updated": the data is from the read before.
String? lastReadText(
  AppLocalizations l10n,
  DateTime? at,
  DateTime now, {
  bool failed = false,
}) {
  if (at == null) return null;
  final age = now.difference(at);
  if (age.inMinutes < 1) {
    return failed ? l10n.hbReadUnderMinute : l10n.hbReadJustNow;
  }
  if (age.inMinutes < 60) return l10n.hbReadMinutesAgo(age.inMinutes);
  if (age.inHours < 24) return l10n.hbReadHoursAgo(age.inHours);
  final today = CalendarDay.of(now);
  return l10n.hbReadOn(weighInDay(l10n, CalendarDay.of(at), today));
}

/// `Read from Apple Health: Weight 412 (Jul 21, 2015 – Oct 5) · Body fat
/// 380 (…) · Lean mass 0 · 2 left out as unlikely`.
String bodySummaryText(
  AppLocalizations l10n,
  Map<HealthBodyMetric, BodyMetricSummary> summary,
  CalendarDay today,
  String store,
) {
  String part(String name, BodyMetricSummary? of) => switch (of) {
    BodyMetricSummary(:final count, first: final from?, last: final to?) =>
      l10n.hbSumRange(
        name,
        count,
        weighInDay(l10n, from, today),
        weighInDay(l10n, to, today),
      ),
    _ => l10n.hbSumCount(name, of?.count ?? 0),
  };
  final leftOut = summary.values.fold(0, (sum, s) => sum + s.leftOut);
  final parts = [
    part(l10n.hbSumWeight, summary[HealthBodyMetric.weight]),
    part(l10n.hbBodyFat, summary[HealthBodyMetric.bodyFat]),
    part(l10n.hbLeanMass, summary[HealthBodyMetric.leanMass]),
    if (leftOut > 0) l10n.hbSumLeftOut(leftOut),
  ];
  return l10n.hbSumTitle(store, parts.join(' · '));
}
