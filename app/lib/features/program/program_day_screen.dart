import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import 'day_detail_state.dart';
import 'day_plan_view.dart';
import 'plan_text.dart';
import 'run_widgets.dart';
import 'week_kind_control.dart';
import '../common/glass/glass.dart';
import '../coaching/coaching.dart';

/// One day of the run, looked at without starting its workout.
class ProgramDayScreen extends ConsumerWidget {
  const ProgramDayScreen({
    required this.weekNumber,
    required this.dayId,
    super.key,
  });

  final int weekNumber;
  final String dayId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = dayDetailProvider((weekNumber, dayId));
    final detail = ref.watch(provider);
    final loaded = detail.value;
    final label = loaded?.state.run.week(weekNumber).label;
    final kind = loaded?.state.run.week(weekNumber).kind;
    final program = loaded?.state.run.program;
    final week = l10n.planWeek(planUnitOf(program), weekNumber);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Row(
          children: [
            Flexible(
              child: Text(
                // A plain set of routines has no weeks to name.
                program != null && program.weeks.isEmpty
                    ? l10n.plan(program.name)
                    : [week, if (label != null) l10n.plan(label)].join(' · '),
                overflow: TextOverflow.ellipsis,
                style: AppText.cardTitleSm.copyWith(color: context.c.mu),
              ),
            ),
            if (kind != null && kind.isEasy) ...[
              const SizedBox(width: 8),
              WeekKindBadge(kind),
            ],
          ],
        ),
        actions: [
          if (program != null && watchPlanManager(ref) == null)
            EditDayButton(
              programId: program.id,
              weekNumber: weekNumber,
              dayId: dayId,
            ),
        ],
      ),
      body: detail.when(
        skipLoadingOnReload: true,
        data: (detail) => detail == null
            ? Center(child: Text(l10n.dayNotFound, style: AppText.bodyLg))
            : DayPlanBody(detail: detail),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            LoadFailed(onRetry: () => ref.invalidate(provider)),
      ),
      bottomNavigationBar: loaded == null ? null : DayActionBar(detail: loaded),
    );
  }
}
