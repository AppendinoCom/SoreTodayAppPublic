import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../domain/coaching/client_calendar.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../program/run_widgets.dart';
import 'client_summary_card.dart';
import 'client_week_card.dart';
import 'coach_clients_page.dart';

/// One month of a client: each day marked done, planned, missed or noted.
/// A day opens with what is on it and what the coach can do there.
class ClientMonthCard extends ConsumerStatefulWidget {
  const ClientMonthCard({
    required this.clientId,
    required this.today,
    required this.actions,
    super.key,
  });

  final String clientId;
  final CalendarDay today;
  final ClientDayActions actions;

  @override
  ConsumerState<ClientMonthCard> createState() => _ClientMonthCardState();
}

class _ClientMonthCardState extends ConsumerState<ClientMonthCard> {
  late CalendarDay _month = CalendarDay(
    widget.today.year,
    widget.today.month,
    1,
  );

  void _move(int months) => setState(
    () => _month = CalendarDay(_month.year, _month.month + months, 1),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final query = (clientId: widget.clientId, month: _month);
    final loaded = ref.watch(clientMonthProvider(query));
    final shown = shownWhileLoading(
      loaded,
      ref.read(coachCacheProvider).get<ClientCalendar>(('month', query)),
    );
    final calendar = shown?.value;
    final actions = shown?.readOnly ?? true
        ? ClientDayActions(onWorkout: widget.actions.onWorkout)
        : widget.actions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              key: const ValueKey('client_month_back'),
              tooltip: l10n.clientMonthBack,
              onPressed: () => _move(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM(l10n.localeName)
                    .format(DateTime(_month.year, _month.month)),
                key: const ValueKey('client_month_title'),
                textAlign: TextAlign.center,
                style: AppText.cardTitle.copyWith(color: c.tx),
              ),
            ),
            IconButton(
              key: const ValueKey('client_month_next'),
              tooltip: l10n.clientMonthNext,
              onPressed: () => _move(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        if (shown?.offline ?? false) ...[
          OfflineNote(empty: calendar == null),
          const SizedBox(height: 12),
        ],
        if (shown?.refreshing ?? false) const RefreshingLine(),
        if (calendar != null)
          _Grid(
            month: _month,
            calendar: calendar,
            today: widget.today,
            onDay: (day) => _openDay(context, calendar.day(day), actions),
          )
        else if (loaded is AsyncError)
          LoadFailed(onRetry: () => ref.invalidate(clientMonthProvider(query)))
        else if (shown == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        const SizedBox(height: 8),
        const _Legend(),
      ],
    );
  }

  Future<void> _openDay(
    BuildContext context,
    ClientDay day,
    ClientDayActions actions,
  ) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) {
      void then(VoidCallback act) {
        Navigator.of(sheet).pop();
        act();
      }

      final l10n = AppLocalizations.of(sheet);
      final onNote = actions.onNote;
      final onPlan = actions.onPlan;
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            key: const ValueKey('client_day_sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                dayLabel(l10n, day.day, widget.today),
                style: AppText.section.copyWith(color: sheet.c.tx),
              ),
              const SizedBox(height: 8),
              ClientDayContent(
                day: day,
                today: widget.today,
                actions: ClientDayActions(
                  onWorkout: (w) => then(() => actions.onWorkout(w)),
                  onNote: onNote == null
                      ? null
                      : (d, n) => then(() => onNote(d, n)),
                  onPlan: onPlan == null
                      ? null
                      : (d, i) => then(() => onPlan(d, i)),
                ),
              ),
              const SizedBox(height: 12),
              if (onPlan != null || onNote != null)
                Row(
                  children: [
                    if (onPlan != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('client_day_plan'),
                          onPressed: () => then(() => onPlan(day.day, null)),
                          icon: const Icon(
                            Icons.edit_calendar_outlined,
                            size: 18,
                          ),
                          label: Text(l10n.clientPlanSession),
                        ),
                      ),
                    const SizedBox(width: 10),
                    if (onNote != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('client_day_note'),
                          onPressed: () => then(() => onNote(day.day, null)),
                          icon: const Icon(
                            Icons.add_comment_outlined,
                            size: 18,
                          ),
                          label: Text(l10n.clientAddDayNote),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// What a day of the grid shows.
enum _Mark { done, planned, missed, none }

_Mark _markOf(ClientDay day, CalendarDay today) {
  if (day.workouts.any((workout) => workout.finished)) return _Mark.done;
  final sessions = day.planned.where((item) => !item.rest);
  if (sessions.isEmpty) return _Mark.none;
  return day.day.isBefore(today) ? _Mark.missed : _Mark.planned;
}

class _Grid extends StatelessWidget {
  const _Grid({
    required this.month,
    required this.calendar,
    required this.today,
    required this.onDay,
  });

  final CalendarDay month;
  final ClientCalendar calendar;
  final CalendarDay today;
  final void Function(CalendarDay day) onDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final weeks = monthWeeks(month);
    final names = DateFormat.E(l10n.localeName);
    return SurfaceCard(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Row(
            children: [
              for (final day in weeks.first)
                Expanded(
                  child: Text(
                    names.format(DateTime(day.year, day.month, day.day)),
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (final week in weeks)
            Row(
              children: [
                for (final day in week)
                  Expanded(
                    child: _DayCell(
                      day: calendar.day(day),
                      inMonth: day.month == month.month,
                      today: today,
                      onTap: () => onDay(day),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.inMonth,
    required this.today,
    required this.onTap,
  });

  final ClientDay day;
  final bool inMonth;
  final CalendarDay today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final mark = _markOf(day, today);
    final isToday = day.day == today;
    return InkWell(
      key: ValueKey('client_month_${day.day.toIso()}'),
      borderRadius: BorderRadius.circular(AppRadii.option),
      onTap: onTap,
      child: Container(
        height: 48,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isToday ? c.acl : null,
          borderRadius: BorderRadius.circular(AppRadii.option),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day.day}',
              style: AppText.bodySm.copyWith(
                color: !inMonth ? c.li : (isToday ? c.acd : c.tx),
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (mark != _Mark.none) _Dot(mark: mark),
                if (day.notes.isNotEmpty) ...[
                  const SizedBox(width: 3),
                  Icon(Icons.chat_bubble_rounded, size: 8, color: c.acd),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.mark});

  final _Mark mark;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = switch (mark) {
      _Mark.done => c.gr,
      _Mark.missed => c.rd,
      _ => c.mu,
    };
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: mark == _Mark.planned ? null : color,
        border: Border.all(color: color, width: 1.5),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Widget item(Widget mark, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 4),
        Text(text, style: AppText.caption.copyWith(color: c.mu)),
      ],
    );
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      children: [
        item(const _Dot(mark: _Mark.done), l10n.clientLegendDone),
        item(const _Dot(mark: _Mark.planned), l10n.dayPlanned),
        item(const _Dot(mark: _Mark.missed), l10n.clientDayMissed),
        item(
          Icon(Icons.chat_bubble_rounded, size: 8, color: c.acd),
          l10n.clientLegendNote,
        ),
      ],
    );
  }
}
