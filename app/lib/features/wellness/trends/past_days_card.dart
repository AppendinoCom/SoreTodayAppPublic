import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/wellness_history.dart';
import '../../../domain/wellness/wellness_trends.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import '../readiness/readiness_text.dart';
import 'trend_nav.dart';
import 'trend_providers.dart';

/// Days (docs/APP_FOCUS.md part 4, 9): the past days of the range, newest
/// first, each with its Readiness dot, the two scores and whether it was
/// checked in; a tap opens the Day page. The first seven, then *Show all*.
class PastDaysCard extends ConsumerStatefulWidget {
  const PastDaysCard({super.key});

  @override
  ConsumerState<PastDaysCard> createState() => _PastDaysCardState();
}

class _PastDaysCardState extends ConsumerState<PastDaysCard> {
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final days = ref.watch(pastDaysProvider);
    final shown = _all ? days : days.take(TrendRules.daysShown).toList();
    return StatsCard(
      key: const Key('wellness_days'),
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (days.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l10n.wtrNoneInRange,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
          for (final (i, day) in shown.indexed) ...[
            if (i > 0) Divider(height: 1, color: c.divider),
            _DayRow(day: day),
          ],
          if (shown.length < days.length)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('wellness_days_all'),
                onPressed: () => setState(() => _all = true),
                child: Text(l10n.wtrShowAll(days.length)),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayRow extends ConsumerWidget {
  const _DayRow({required this.day});

  final PastDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final band = day.band;
    final name = DateFormat.MMMEd(l10n.localeName).format(day.day.at(12, 0));
    final scores = day.readiness == null && day.sleep == null
        ? l10n.wlNoData
        : l10n.wtrDayScores(
            day.readiness?.toString() ?? '–',
            day.sleep?.toString() ?? '–',
          );
    return InkWell(
      key: Key('wellness_day_${day.day.toIso()}'),
      onTap: () => openWellnessDay(context, ref, day.day),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: band == null ? null : readinessColors(c, band).$1,
                border: band == null
                    ? Border.all(color: c.bds, width: 1.5)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(name, style: AppText.bodySm.copyWith(color: c.tx)),
            ),
            Text(
              scores,
              semanticsLabel: l10n.wtrDayScoresSpoken(
                day.readiness?.toString() ?? l10n.wlNoData,
                day.sleep?.toString() ?? l10n.wlNoData,
              ),
              style: AppText.caption.copyWith(
                color: c.mu,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 76,
              child: Text(
                day.checkedIn ? l10n.wtrCheckedIn : l10n.wtrNoCheckIn,
                textAlign: TextAlign.end,
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.li, size: 20),
          ],
        ),
      ),
    );
  }
}
