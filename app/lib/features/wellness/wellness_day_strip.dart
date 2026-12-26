import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import 'wellness_providers.dart';

/// The most weeks the strip pages back.
const _maxPages = 53;

/// Seven days at a time, the last page ending today; swiping right goes
/// back a week (docs/WELLNESS.md §5.2, 1). A tap picks the day the page
/// shows.
class WellnessDayStrip extends ConsumerStatefulWidget {
  const WellnessDayStrip({super.key});

  @override
  ConsumerState<WellnessDayStrip> createState() => _WellnessDayStripState();
}

class _WellnessDayStripState extends ConsumerState<WellnessDayStrip> {
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(wellnessTodayProvider);
    final shown = ref.watch(wellnessShownDayProvider);
    final start = ref.watch(logStartProvider);
    final weeks = start == null ? 1 : start.daysUntil(today) ~/ 7 + 1;
    return SizedBox(
      height: 64,
      child: PageView.builder(
        key: const Key('wellness_day_strip'),
        controller: _pages,
        reverse: true,
        itemCount: weeks.clamp(1, _maxPages),
        itemBuilder: (context, page) {
          final last = today.addDays(-7 * page);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (var back = 6; back >= 0; back--)
                  Expanded(
                    child: _Day(
                      day: last.addDays(-back),
                      selected: last.addDays(-back) == shown,
                      onTap: () => ref
                          .read(wellnessDayChoiceProvider.notifier)
                          .select(last.addDays(-back)),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.selected, required this.onTap});

  final CalendarDay day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final locale = AppLocalizations.of(context).localeName;
    final date = day.at(12, 0);
    final color = selected ? c.acd : c.tx;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: selected ? c.acl : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('wellness_day_${day.toIso()}'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                DateFormat.EEEEE(locale).format(date),
                style: AppText.caption.copyWith(color: selected ? c.acd : c.mu),
              ),
              const SizedBox(height: 2),
              Text('${day.day}', style: AppText.section.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
