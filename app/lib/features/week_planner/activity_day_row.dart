import 'package:material_ui/material_ui.dart';

import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/choice_group.dart';
import '../../app/theme.dart';
import '../common/formatting.dart';
import '../common/option_sheet.dart';

/// The day an activity is planned on, in full (`Tuesday 15 December`,
/// `Today · Saturday 12 December`), and a tap from the list of [days] to
/// change it, each day in full too.
class ActivityDayRow extends StatelessWidget {
  const ActivityDayRow({
    required this.days,
    required this.selected,
    required this.today,
    required this.onChanged,
    super.key,
  });

  final List<CalendarDay> days;
  final CalendarDay selected;
  final CalendarDay today;
  final ValueChanged<CalendarDay> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final relative = relativeDayText(l10n, selected, today);
    return ChoiceGroup(
      children: [
        Semantics(
          button: true,
          label: '${l10n.paWhen}, ${activityDayText(l10n, selected, today)}',
          excludeSemantics: true,
          child: InkWell(
            key: const ValueKey('act_when'),
            onTap: () => _pick(context, l10n),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              child: Row(
                children: [
                  Icon(Icons.event_rounded, size: 22, color: c.ac),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullDayText(l10n, selected),
                          key: const ValueKey('act_when_day'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyLg.copyWith(
                            color: c.tx,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (relative != null)
                          Text(
                            relative,
                            style: AppText.caption.copyWith(color: c.mu),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    l10n.paChange,
                    style: AppText.bodySm.copyWith(color: c.acd),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.li),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context, AppLocalizations l10n) async {
    final picked = await showOptionSheet<CalendarDay>(
      context,
      title: l10n.paWhenTitle,
      selected: {selected},
      groups: [
        SheetOptionGroup([
          for (final day in days)
            SheetOption(day, activityDayText(l10n, day, today)),
        ]),
      ],
    );
    final day = picked?.firstOrNull;
    if (day != null) onChanged(day);
  }
}

/// `Saturday 12 December`.
String fullDayText(AppLocalizations l10n, CalendarDay day) =>
    weekdayFormat(l10n.localeName, long: true).format(day.at(12, 0));

/// `Today` or `Tomorrow`; `null` for any other day.
String? relativeDayText(
  AppLocalizations l10n,
  CalendarDay day,
  CalendarDay today,
) => day == today
    ? l10n.paToday
    : day == today.addDays(1)
    ? l10n.paTomorrow
    : null;

/// `Saturday 12 December`, with `Today · ` or `Tomorrow · ` before it
/// when it is.
String activityDayText(
  AppLocalizations l10n,
  CalendarDay day,
  CalendarDay today,
) {
  final full = fullDayText(l10n, day);
  final relative = relativeDayText(l10n, day, today);
  return relative == null ? full : l10n.paDayRelative(relative, full);
}
