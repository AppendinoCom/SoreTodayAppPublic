import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import '../../data/week_plan_providers.dart';
import '../../domain/week_plan/week_plan.dart';
import '../week_plan/week_plan.dart';
import '../wellness/wellness.dart';
import 'week_strip_provider.dart';

/// This week under Today's card: seven days (done, planned, today), one
/// line of totals and one of recovery (left to the soreness card when that
/// shows); "See your week" opens the week.
/// Without any plan for the week it invites to plan one.
class WeekStripCard extends ConsumerWidget {
  const WeekStripCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final view = ref.watch(weekStripProvider);
    if (view == null) return const SizedBox.shrink();
    final routineWeek = view.routineWeek;
    void openWeek() =>
        context.push(routineWeek == null ? plannedWeekRoute : weekPlanRoute);
    final totals = _totalsText(l10n, view.glance);
    // The soreness card above says the same, more closely.
    final recovery = ref.watch(sorenessProvider) == null ? view.recovery : null;
    return SurfaceCard(
      key: const ValueKey('week_strip'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.weekThisWeek,
                  style: AppText.section.copyWith(color: c.tx),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    key: const ValueKey('wp_today_open'),
                    onPressed: openWeek,
                    child: Text(l10n.wpOpen, textAlign: TextAlign.end),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final day in view.days)
                Expanded(
                  child: _Day(
                    day: day,
                    onTap: _routineDayOf(routineWeek, day) == null
                        ? null
                        : () => showDaySheet(
                            context,
                            ref,
                            routineWeek!,
                            _routineDayOf(routineWeek, day)!,
                          ),
                  ),
                ),
            ],
          ),
          Divider(height: 24, color: c.divider),
          if (!view.hasPlan)
            _Invite(onTap: openWeek)
          else ...[
            if (totals.isNotEmpty)
              Text(
                totals,
                key: const ValueKey('week_strip_totals'),
                style: AppText.bodySm.copyWith(color: c.tx),
              ),
          ],
          if (recovery != null) ...[
            const SizedBox(height: 6),
            InkWell(
              key: const ValueKey('week_strip_recovery'),
              onTap: () => context.push(recoveryRoute),
              child: Row(
                children: [
                  Icon(Icons.battery_5_bar_rounded, size: 18, color: c.mu),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      [
                        recovery.legsFresh
                            ? l10n.thLegsFresh
                            : l10n.thLegsRecovering,
                        recovery.upperFresh
                            ? l10n.thUpperFresh
                            : l10n.thUpperRecovering,
                      ].join(' · '),
                      style: AppText.secondary.copyWith(color: c.mu),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "2 of 4 lifting days · 45 of 90 min cardio"; "1 of 8 workouts this
/// cycle" for a program that counts in cycles of ten days, not in weeks.
String _totalsText(AppLocalizations l10n, WeekGlance glance) {
  final planned = glance.strengthPlanned;
  final target = glance.cardioTarget;
  return [
    if (planned != null && glance.isCycle)
      l10n.thCycleWorkouts(glance.strengthDone, planned)
    else if (planned != null)
      l10n.thLiftingDays(glance.strengthDone, planned)
    else if (glance.strengthDone > 0)
      l10n.thLiftingDone(glance.strengthDone),
    if (target != null)
      l10n.thCardioOf(glance.cardioMinutes, target)
    else if (glance.cardioMinutes > 0)
      l10n.thCardioMinutes(glance.cardioMinutes),
  ].join(' · ');
}

/// One day: its letter and its date in a circle that says what it holds.
PlannedDay? _routineDayOf(WeekState? week, StripDay day) =>
    week?.schedule.where((d) => d.day == day.day).firstOrNull;

class _Day extends StatelessWidget {
  const _Day({required this.day, this.onTap});

  final StripDay day;

  /// A day of the routine week opens its sheet.
  final VoidCallback? onTap;

  static const _size = 34.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final at = day.day.at(12, 0);
    final trained = day.mark == StripMark.trained;
    final ring = switch (day.mark) {
      _ when day.isToday => c.ac,
      StripMark.lifting => c.li,
      StripMark.cardio => c.bl,
      _ => null,
    };
    final textColor = trained
        ? c.onAccent
        : day.mark == StripMark.free && !day.isToday
        ? c.li
        : day.mark == StripMark.cardio
        ? c.bl
        : c.tx;
    final state = switch (day.mark) {
      StripMark.trained => l10n.thStripTrained,
      StripMark.lifting => l10n.thStripLifting,
      StripMark.cardio => l10n.thStripCardio,
      StripMark.free => l10n.thStripFree,
    };
    final mark = Semantics(
      button: onTap != null,
      label: l10n.thStripDay(
        DateFormat.MMMMEEEEd(l10n.localeName).format(at),
        state,
      ),
      excludeSemantics: true,
      child: Column(
        key: ValueKey('week_strip_${day.day.toIso()}'),
        children: [
          Text(
            DateFormat.EEEEE(l10n.localeName).format(at),
            style: AppText.caption.copyWith(
              color: day.isToday ? c.acd : c.mu,
              fontWeight: day.isToday ? FontWeight.w700 : null,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: _size,
            height: _size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: trained ? c.ac : null,
              border: ring == null
                  ? null
                  : Border.all(color: ring, width: day.isToday ? 2 : 1.5),
            ),
            child: FittedBox(
              child: Text(
                '${day.day.day}',
                style: AppText.bodySm.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return mark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.tile),
      child: mark,
    );
  }
}

/// No plan behind the week: the invitation to plan it.
class _Invite extends StatelessWidget {
  const _Invite({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return InkWell(
      key: const ValueKey('wp_invite'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.option),
      child: Row(
        children: [
          IconTile(
            Icons.calendar_view_week_rounded,
            color: c.acd,
            tint: c.acl,
            size: 36,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.wpInviteTitle,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
                Text(
                  l10n.wpInviteBody,
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.mu),
        ],
      ),
    );
  }
}
