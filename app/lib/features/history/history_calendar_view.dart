import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/periods.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/sentence_case.dart';
import '../common/stats/stats_widgets.dart';
import 'history_model.dart';
import 'history_workout_card.dart';
import '../common/glass/glass.dart';

/// A month at a time with the training days marked; below it the workouts
/// of the picked day, or of the whole month while none is picked.
class HistoryCalendarView extends StatefulWidget {
  const HistoryCalendarView({
    required this.entries,
    required this.now,
    required this.unit,
    super.key,
  });

  final List<HistoryEntry> entries;
  final DateTime now;
  final WeightUnit unit;

  @override
  State<HistoryCalendarView> createState() => _HistoryCalendarViewState();
}

class _HistoryCalendarViewState extends State<HistoryCalendarView> {
  late DateTime _month = monthStartOf(widget.now);
  DateTime? _picked;

  void _turn(int months) => setState(() {
    _month = DateTime(_month.year, _month.month + months);
    _picked = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final ofMonth = [
      for (final entry in widget.entries)
        if (monthStartOf(entry.workout.startedAt) == _month) entry,
    ];
    final trained = {for (final e in ofMonth) dayOf(e.workout.startedAt)};
    final shown = _picked == null
        ? ofMonth
        : [
            for (final entry in ofMonth)
              if (dayOf(entry.workout.startedAt) == _picked) entry,
          ];
    final isCurrent = _month == monthStartOf(widget.now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24).underBars(context),
      children: [
        StatsCard(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: l10n.histPrevMonth,
                    onPressed: () => _turn(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(child: Center(child: MonthTitleText(_month))),
                  IconButton(
                    tooltip: l10n.histNextMonth,
                    onPressed: isCurrent ? null : () => _turn(1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              _MonthGrid(
                month: _month,
                today: dayOf(widget.now),
                trained: trained,
                picked: _picked,
                onPick: (day) =>
                    setState(() => _picked = day == _picked ? null : day),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
          child: Text(
            l10n.histDays(trained.length),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ),
        if (shown.isEmpty && _picked != null)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                l10n.histNoWorkoutThatDay,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
            ),
          ),
        for (final entry in shown)
          HistoryWorkoutCard(entry: entry, unit: widget.unit),
      ],
    );
  }
}

/// The name of a month as a heading.
class MonthTitleText extends StatelessWidget {
  const MonthTitleText(this.month, {super.key});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final name = MaterialLocalizations.of(context).formatMonthYear(month);
    return Text(
      name[0].toUpperCase() + name.substring(1),
      style: AppText.cardTitle.copyWith(color: context.c.tx),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.today,
    required this.trained,
    required this.picked,
    required this.onPick,
  });

  final DateTime month;
  final DateTime today;
  final Set<DateTime> trained;
  final DateTime? picked;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final material = MaterialLocalizations.of(context);
    // 0 is Sunday in MaterialLocalizations; DateTime.weekday has 7 for it.
    final first = material.firstDayOfWeekIndex;
    final lead = (DateTime(month.year, month.month).weekday % 7 - first) % 7;
    final dayCount = DateUtils.getDaysInMonth(month.year, month.month);
    final rows = ((lead + dayCount) / 7).ceil();
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    material.narrowWeekdays[(first + i) % 7].upperIn(context),
                    style: AppText.caption.copyWith(color: c.li),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < rows; row++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: _cell(context, row * 7 + column - lead + 1, dayCount),
                ),
            ],
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, int number, int dayCount) {
    if (number < 1 || number > dayCount) return const SizedBox(height: 44);
    final c = context.c;
    final day = DateTime(month.year, month.month, number);
    final isTrained = trained.contains(day);
    final isPicked = day == picked;
    final isToday = day == today;
    return SizedBox(
      height: 44,
      child: Center(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isTrained ? () => onPick(day) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isPicked
                  ? c.inverse
                  : isTrained
                  ? c.ac
                  : null,
              border: isToday && !isTrained
                  ? Border.all(color: c.ac, width: 1.5)
                  : null,
            ),
            child: Text(
              '$number',
              style: AppText.bodySm.copyWith(
                fontWeight: isTrained ? FontWeight.w600 : FontWeight.w400,
                color: isPicked
                    ? c.onInverse
                    : isTrained
                    ? c.onAccent
                    : day.isAfter(today)
                    ? c.li
                    : c.tx,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
