import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/load_forecast.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../domain/week_planner/week_actuals.dart';
import '../../domain/week_planner/week_progress.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'planner_providers.dart';
import 'planner_text.dart';

/// One day of the week: its name and date, today marked, and what it
/// holds, each item with where it stands. A tap opens the day.
class WeekDayRow extends StatelessWidget {
  const WeekDayRow({
    required this.week,
    required this.day,
    required this.onTap,
    this.forecast,
    super.key,
  });

  final PlannedWeek week;
  final CalendarDay day;
  final VoidCallback onTap;

  /// How fresh the legs and the upper body will be that morning; days
  /// after today only.
  final PartsForecast? forecast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isToday = day == week.today;
    final all = week.on(day);
    final items = withoutBlocks(all);
    final block = blockMinutesOf(all);
    final actual = week.actuals[day];
    return SurfaceCard(
      key: ValueKey('wp_day_${day.toIso()}'),
      onTap: onTap,
      color: isToday ? c.acl : null,
      borderColor: isToday ? c.ac.withValues(alpha: 0.5) : null,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plannerWeekday(l10n, day),
                  style: AppText.eyebrow.copyWith(
                    color: isToday ? c.acd : c.mu,
                  ),
                ),
                Text(
                  '${day.day}',
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (items.isEmpty)
                  _Empty(day: day, week: week, actual: actual)
                else
                  for (final item in items)
                    PlannedItemLine(
                      item: item,
                      status: week.status(item),
                      cardioAfter: item.kind == PlannedKind.strength
                          ? block
                          : null,
                    ),
                if (forecast case final f?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.wpForecast(
                        bandText(l10n, f.legs),
                        bandText(l10n, f.upper),
                      ),
                      key: ValueKey('wp_forecast_${day.toIso()}'),
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `fresh`, `recovering`, `tired`.
String bandText(AppLocalizations l10n, FreshnessBand band) => switch (band) {
  FreshnessBand.fresh => l10n.wpBandFresh,
  FreshnessBand.recovering => l10n.wpBandRecovering,
  FreshnessBand.tired => l10n.wpBandTired,
};

/// A day with nothing planned: what was done on it, if anything.
class _Empty extends StatelessWidget {
  const _Empty({required this.day, required this.week, this.actual});

  final CalendarDay day;
  final PlannedWeek week;
  final DayActual? actual;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = didText(l10n, actual) ?? l10n.wpNothing;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(text, style: AppText.secondary.copyWith(color: context.c.mu)),
    );
  }
}

/// `You trained: lifting, 20 min cardio`; `null` when nothing was done.
String? didText(AppLocalizations l10n, DayActual? did) =>
    did != null && (did.lifted || did.didCardio)
    ? l10n.wpDidThis(
        [
          if (did.lifted) l10n.wpDidLifting,
          if (did.didCardio) l10n.wpDidCardio(did.cardioMinutes),
        ].join(', '),
      )
    : null;

/// One planned item: icon, title, minutes and zone, and its status.
class PlannedItemLine extends StatelessWidget {
  const PlannedItemLine({
    required this.item,
    required this.status,
    this.cardioAfter,
    super.key,
  });

  final PlannedSession item;
  final PlannedStatus status;

  /// Minutes of the block after lifting that goes with this lifting.
  final int? cardioAfter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final line = [
      plannedLine(l10n, item),
      if (cardioAfter case final minutes?) l10n.wpPlusCardio(minutes),
    ].where((part) => part.isNotEmpty).join(' · ');
    final tint = switch (item.kind) {
      PlannedKind.strength => (c.acd, c.acl),
      PlannedKind.cardio => (c.bl, c.bll),
      PlannedKind.rest => (c.mu, c.divider),
    };
    return Padding(
      key: ValueKey('wp_item_${item.id}'),
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          IconTile(plannedIcon(item), color: tint.$1, tint: tint.$2, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plannedTitle(l10n, item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitleSm.copyWith(
                    color: item.isRest ? c.mu : c.tx,
                  ),
                ),
                if (line.isNotEmpty)
                  Text(line, style: AppText.caption.copyWith(color: c.mu)),
              ],
            ),
          ),
          if (!item.isRest) StatusMark(status: status),
        ],
      ),
    );
  }
}

/// Done (a tick), missed (a word in amber), else nothing.
class StatusMark extends StatelessWidget {
  const StatusMark({required this.status, super.key});

  final PlannedStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return switch (status) {
      PlannedStatus.done => Tooltip(
        message: l10n.wpStatusDone,
        child: Icon(Icons.check_circle_rounded, color: c.gr, size: 22),
      ),
      PlannedStatus.missed => Text(
        l10n.wpStatusMissed,
        style: AppText.caption.copyWith(color: c.am),
      ),
      PlannedStatus.skipped => Text(
        l10n.wpStatusSkipped,
        style: AppText.caption.copyWith(color: c.mu),
      ),
      PlannedStatus.today || PlannedStatus.upcoming => const SizedBox.shrink(),
    };
  }
}

/// The week in numbers against the plan.
class WeekTotalsCard extends StatelessWidget {
  const WeekTotalsCard({required this.totals, this.title, super.key});

  final WeekTotals totals;

  /// What the card is about; `This week` when not given.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final zones = totals.zoneMinutesDone;
    return SurfaceCard(
      key: const ValueKey('wp_totals'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(title ?? l10n.wpTotalsTitle),
          const SizedBox(height: 8),
          Row(
            children: [
              _Number(
                label: l10n.wpTotalsSessions,
                value: l10n.glanceOf(
                  totals.sessionsDone,
                  totals.sessionsPlanned,
                ),
              ),
              _Number(
                label: l10n.wpTotalsSets,
                value: l10n.wpSetsDone(totals.workSets),
              ),
              _Number(
                label: l10n.wpTotalsCardio,
                value: l10n.wpMinutesOf(
                  totals.cardioMinutesDone,
                  totals.cardioMinutesGoal,
                ),
              ),
            ],
          ),
          if (totals.zone2MinutesPlanned > 0 || zones != null) ...[
            Divider(height: 18, color: c.divider),
            Text(
              l10n.wpTotalsZones,
              style: AppText.caption.copyWith(color: c.mu),
            ),
            Text(
              zones == null
                  ? l10n.wpZone2Planned(totals.zone2MinutesPlanned)
                  : l10n.wpZonesDone(
                      zones[0],
                      zones[1],
                      zones[2],
                      zones[3],
                      zones[4],
                    ),
              style: AppText.secondary.copyWith(color: c.tx),
            ),
          ],
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption.copyWith(color: c.mu),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.cardTitleSm.copyWith(color: c.tx),
          ),
        ],
      ),
    );
  }
}
