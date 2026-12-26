import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../domain/generator/ahead_plan.dart';
import '../../domain/today/today_training.dart';
import '../cardio/cardio.dart' show doneCardioWhat;
import '../common/cardio_text.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/sentence_case.dart';
import '../week_planner/week_planner.dart';
import 'generate_controller.dart';
import 'smart_readiness_line.dart';

/// What is planned for the next days and what it changed about today's
/// workout, with a way out ("Plan as usual") and a way to add a plan; on
/// top, what the day's Readiness answer changed (READINESS_PLAN.md §11.6).
class SmartAheadCard extends ConsumerWidget {
  const SmartAheadCard({
    required this.state,
    required this.today,
    required this.onPlanAsUsual,
    super.key,
  });

  final GenerateState state;
  final CalendarDay today;
  final ValueChanged<bool> onPlanAsUsual;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final ahead = state.workout.ahead;
    final reason = aheadReason(
      l10n,
      ahead,
      today,
      unit: ref.watch(distanceUnitProvider),
    );
    final muted = AppText.bodySm.copyWith(color: c.mu);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        key: const ValueKey('gen_ahead'),
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 4),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(AppRadii.cardSm),
          border: Border.all(color: c.bd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.smAheadTitle.upperIn(context),
              style: AppText.caption.copyWith(color: c.mu),
            ),
            const SizedBox(height: 6),
            SmartReadinessLine(workout: state.workout),
            if (reason != null)
              Text(
                reason,
                key: const ValueKey('gen_ahead_reason'),
                style: AppText.bodySm.copyWith(
                  color: c.tx,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (state.upcoming.isEmpty)
              Text(l10n.smAheadNone, style: muted)
            else
              for (final plan in state.upcoming)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${plannedTitle(l10n, plan)} · ${whenShort(l10n, today, plan.day)}',
                    key: ValueKey('gen_ahead_${plan.id}'),
                    style: AppText.bodySm.copyWith(color: c.tx),
                  ),
                ),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  key: const ValueKey('gen_add_activity'),
                  onPressed: () => showActivitySheet(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.paAdd),
                ),
                if (reason != null && !state.planAsUsual)
                  TextButton(
                    key: const ValueKey('gen_plan_as_usual'),
                    onPressed: () => onPlanAsUsual(true),
                    child: Text(l10n.smPlanAsUsual),
                  ),
                if (state.planAsUsual)
                  TextButton(
                    key: const ValueKey('gen_follow_plans'),
                    onPressed: () => onPlanAsUsual(false),
                    child: Text(l10n.smFollowPlans),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Why today's workout is as it is because of what is planned: `Lighter
/// on legs: Run · 10 km tomorrow`; `null` when the plans change nothing.
String? aheadReason(
  AppLocalizations l10n,
  AheadAdjustment ahead,
  CalendarDay today, {
  DistanceUnit unit = DistanceUnit.km,
}) {
  if (!ahead.changesAnything) return null;
  final race = ahead.race;
  if (race != null && ahead.because == null && ahead.today == null) {
    return l10n.smTaper(
      plannedTitle(l10n, race),
      _whenFar(l10n, today, race.day),
    );
  }
  final done = ahead.today;
  if (done != null) return _todayReason(l10n, ahead, done, unit);
  final because = ahead.because;
  if (because == null) return null;
  final when = _when(l10n, today, because.day);
  final what = plannedTitle(l10n, because);
  if (ahead.harder) return l10n.smHarder(when);
  return switch (ahead.spared) {
    SparedPart.upper => l10n.smLighterUpper(what, when),
    SparedPart.legs
        when because.kind == PlannedKind.strength &&
            ahead.legs < muchLighterFrom =>
      l10n.smEasyCardio(what, when),
    _ => l10n.smLighterLegs(what, when),
  };
}

/// Why a workout of today is as it is because of cardio done earlier:
/// `Lighter on legs: Run outside · 10 km · 55 min today`, `No cardio
/// block: Run outside · 5.2 km · 31 min today`.
String _todayReason(
  AppLocalizations l10n,
  AheadAdjustment ahead,
  DoneCardio done,
  DistanceUnit unit,
) {
  final what = doneCardioWhat(l10n, done, unit);
  final when = l10n.smWhenToday;
  return switch (ahead.spared) {
    SparedPart.legs => l10n.smLighterLegs(what, when),
    SparedPart.upper => l10n.smLighterUpper(what, when),
    null => l10n.smNoCardioBlock(what, when),
  };
}

/// `tomorrow`, `on Friday`, `in 10 days`.
String _whenFar(AppLocalizations l10n, CalendarDay today, CalendarDay day) =>
    today.daysUntil(day) <= 6
    ? _when(l10n, today, day)
    : l10n.ppWhenIn(today.daysUntil(day));

/// `tomorrow`, `on Friday`.
String _when(AppLocalizations l10n, CalendarDay today, CalendarDay day) =>
    today.daysUntil(day) == 1
    ? l10n.smWhenTomorrow
    : l10n.smWhenOn(DateFormat.EEEE(l10n.localeName).format(day.at(12, 0)));

/// `Tomorrow`, `Friday`.
String whenShort(AppLocalizations l10n, CalendarDay today, CalendarDay day) =>
    today.daysUntil(day) == 1
    ? l10n.paTomorrow
    : DateFormat.EEEE(l10n.localeName).format(day.at(12, 0));
