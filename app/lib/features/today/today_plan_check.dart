import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/week_plan_providers.dart';
import '../program/program.dart';

/// The plan the lifter follows now, checked against their goal: the
/// program in use, else the standing week once it has a training day.
/// Nothing when there is no plan to check.
class TodayPlanCheck extends ConsumerWidget {
  const TodayPlanCheck({this.isFirst = false, super.key});

  /// Nothing stands above it, so it needs no room there.
  final bool isFirst;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subject = planCheckSubjectOf(ref);
    if (subject == null) return const SizedBox.shrink();
    return Padding(
      key: const ValueKey('today_plan_check'),
      padding: EdgeInsets.only(top: isFirst ? 0 : 12),
      child: AnalysisCard(subject: subject),
    );
  }

  /// What there is to check, `null` without a plan: for a layout that puts
  /// something beside the card.
  static AnalysisSubject? planCheckSubjectOf(WidgetRef ref) {
    final run = ref.watch(runStateProvider).value;
    if (run != null && !run.run.isPaused) {
      return ProgramSubject(run.run.program);
    }
    final week = ref.watch(weekStateProvider).value;
    if (week == null || week.plan.trainingDays == 0) return null;
    return WeekPlanSubject(week.plan, week.routines);
  }
}
