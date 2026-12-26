import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/day_planning.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import 'planner_providers.dart';

/// The week shown and arrows to the one before and after; away from this
/// week, a way back to it.
class WeekSwitcher extends ConsumerWidget {
  const WeekSwitcher({required this.monday, required this.today, super.key});

  /// The Monday of the week shown.
  final CalendarDay monday;
  final CalendarDay today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final offset = ref.read(weekOffsetProvider.notifier);
    final position = WeekPosition.of(monday, today);
    final range = weekRangeText(l10n, monday);
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              key: const ValueKey('wp_week_prev'),
              tooltip: l10n.wpWeekPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: () => offset.go(-1),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    weekName(l10n, position) ?? range,
                    key: const ValueKey('wp_week_label'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitle.copyWith(color: c.tx),
                  ),
                  if (weekName(l10n, position) != null)
                    Text(range, style: AppText.caption.copyWith(color: c.mu)),
                ],
              ),
            ),
            IconButton(
              key: const ValueKey('wp_week_next'),
              tooltip: l10n.wpWeekFollowing,
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => offset.go(1),
            ),
          ],
        ),
        if (position != WeekPosition.current)
          TextButton(
            key: const ValueKey('wp_week_now'),
            onPressed: offset.thisWeek,
            child: Text(l10n.wpBackToThisWeek),
          ),
      ],
    );
  }
}

/// `This week`, `Next week`, `Last week`; `null` for any other.
String? weekName(AppLocalizations l10n, WeekPosition position) =>
    switch (position) {
      WeekPosition.current => l10n.wpWeekThis,
      WeekPosition.next => l10n.wpWeekNext,
      WeekPosition.last => l10n.wpWeekLast,
      WeekPosition.other => null,
    };

/// `14 – 20 Dec`, `28 Dec – 3 Jan`.
String weekRangeText(AppLocalizations l10n, CalendarDay monday) {
  final sunday = monday.addDays(6);
  final (from, to) = weekFormats(
    l10n.localeName,
    inOneMonth: monday.month == sunday.month,
  );
  return l10n.wpWeekRange(
    from.format(monday.at(12, 0)),
    to.format(sunday.at(12, 0)),
  );
}
