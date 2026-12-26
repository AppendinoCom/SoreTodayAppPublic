import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/coaching/client_calendar.dart';
import '../../../domain/coaching/day_note.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../program/run_widgets.dart';
import 'client_summary_card.dart';

/// What the coach can do from a day of a client: open a workout, plan or
/// change a session, write or change a note. The changes are `null` while
/// offline: nothing to edit.
class ClientDayActions {
  const ClientDayActions({required this.onWorkout, this.onNote, this.onPlan});

  final void Function(ClientWorkout workout) onWorkout;

  /// Opens the note editor for a day: a new note when the note is `null`.
  final void Function(CalendarDay day, DayNote? note)? onNote;

  /// Opens the session editor for a day: a new session when `null`.
  final void Function(CalendarDay day, PlannedItem? item)? onPlan;
}

/// A client's week as the coach sees it: each day with what was planned,
/// what was done and the coach's notes, and a way to write a note.
class ClientWeekCard extends StatelessWidget {
  const ClientWeekCard({
    required this.days,
    required this.today,
    required this.actions,
    super.key,
  });

  final List<ClientDay> days;
  final CalendarDay today;
  final ClientDayActions actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (final (index, day) in days.indexed) ...[
            if (index > 0) Divider(height: 1, color: c.divider),
            _DayRow(day: day, today: today, actions: actions),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.today,
    required this.actions,
  });

  final ClientDay day;
  final CalendarDay today;
  final ClientDayActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isToday = day.day == today;
    return Padding(
      key: ValueKey('client_day_${day.day.toIso()}'),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dayLabel(l10n, day.day, today),
                  style: AppText.cardTitleSm.copyWith(
                    color: isToday ? c.acd : c.tx,
                  ),
                ),
              ),
              if (actions.onPlan case final onPlan?)
                IconButton(
                  key: ValueKey('client_plan_${day.day.toIso()}'),
                  tooltip: l10n.clientPlanSession,
                  onPressed: () => onPlan(day.day, null),
                  icon: const Icon(Icons.edit_calendar_outlined, size: 20),
                ),
              if (actions.onNote case final onNote?)
                TextButton.icon(
                  key: ValueKey('client_add_note_${day.day.toIso()}'),
                  onPressed: () => onNote(day.day, null),
                  icon: const Icon(Icons.add_comment_outlined, size: 18),
                  label: Text(l10n.clientAddDayNote),
                ),
            ],
          ),
          ClientDayContent(day: day, today: today, actions: actions),
        ],
      ),
    );
  }
}

/// The workouts, planned sessions and notes of one day; each opens what
/// the coach can do with it.
class ClientDayContent extends StatelessWidget {
  const ClientDayContent({
    required this.day,
    required this.today,
    required this.actions,
    super.key,
  });

  final ClientDay day;
  final CalendarDay today;
  final ClientDayActions actions;

  @override
  Widget build(BuildContext context) {
    final onNote = actions.onNote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._sessions(context),
        for (final note in day.notes)
          _NoteLine(
            note: note,
            onTap: onNote == null ? null : () => onNote(day.day, note),
          ),
      ],
    );
  }

  List<Widget> _sessions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final onPlan = actions.onPlan;
    final done = day.workouts.isNotEmpty;
    final missed = !done && day.day.isBefore(today);
    return [
      for (final workout in day.workouts)
        _Line(
          key: ValueKey('client_workout_${workout.id}'),
          icon: workout.finished
              ? Icons.check_circle_rounded
              : Icons.timelapse_rounded,
          color: workout.finished ? c.gr : c.am,
          text: workout.finished
              ? l10n.routineName(workout.title)
              : '${l10n.routineName(workout.title)} · ${l10n.clientWorkoutOpen}',
          onTap: () => actions.onWorkout(workout),
        ),
      // A day trained shows what was done, not what was planned as well.
      for (final item in day.planned)
        if (!done)
          _Line(
            key: ValueKey('client_planned_${item.id}'),
            icon: item.rest
                ? Icons.bedtime_outlined
                : missed
                ? Icons.event_busy_outlined
                : Icons.circle_outlined,
            color: missed && !item.rest ? c.rd : c.mu,
            text: [
              l10n.routineName(
                item.title ?? (item.rest ? l10n.restDay : l10n.dayPlanned),
              ),
              if (missed && !item.rest) l10n.clientDayMissed,
            ].join(' · '),
            onTap: onPlan == null ? null : () => onPlan(day.day, item),
          ),
      if (!done && day.planned.isEmpty)
        _Line(icon: Icons.remove_rounded, color: c.li, text: l10n.restDay),
    ];
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.color,
    required this.text,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final Color color;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppText.bodySm.copyWith(color: context.c.tx),
            ),
          ),
          if (onTap != null)
            Icon(Icons.chevron_right_rounded, size: 18, color: context.c.li),
        ],
      ),
    );
    return onTap == null
        ? row
        : InkWell(
            borderRadius: BorderRadius.circular(AppRadii.option),
            onTap: onTap,
            child: row,
          );
  }
}

/// The coach's note on the day, with whether the client read it.
class _NoteLine extends StatelessWidget {
  const _NoteLine({required this.note, required this.onTap});

  final DayNote note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: c.acl,
        borderRadius: BorderRadius.circular(AppRadii.option),
        child: InkWell(
          key: ValueKey('client_note_${note.id}'),
          borderRadius: BorderRadius.circular(AppRadii.option),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.chat_bubble_outline_rounded, size: 16, color: c.acd),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.body,
                        style: AppText.bodySm.copyWith(color: c.tx),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        note.isRead ? l10n.dayNoteRead : l10n.clientNoteUnread,
                        style: AppText.caption.copyWith(color: c.mu),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
