import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/tips/deload_week.dart';
import '../../l10n/generated/app_localizations.dart';
import '../coaching/coaching.dart';
import '../common/week_kind_widgets.dart';
import 'plan_text.dart';
import 'run_state.dart';

export '../common/week_kind_widgets.dart' show WeekKindBadge;

/// Asks what week [week] of the run is for and keeps the answer.
Future<void> pickWeekKind(
  BuildContext context,
  WidgetRef ref,
  RunState state,
  int week,
) async {
  final l10n = AppLocalizations.of(context);
  final program = state.run.program;
  final picked = await showWeekKindSheet(
    context,
    title: l10n.planWeek(planUnitOf(program), week),
    current: state.run.week(week).kind,
    hint: looksLikeDeload(program, week) ? l10n.weekKindLooksLighter : null,
  );
  if (picked == null || picked == state.run.week(week).kind) return;
  await ref.read(runControllerProvider).setWeekKind(state, week, picked);
}

/// "This week: Deload ▾": what the week is for, and a way to change it on
/// the spot, without the editor. Nothing for a program without weeks.
class WeekKindControl extends ConsumerWidget {
  const WeekKindControl({required this.state, required this.week, super.key});

  final RunState state;
  final int week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.run.program.weeks.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final kind = state.run.week(week).kind;
    final unit = planUnitOf(state.run.program);
    final color = kind.isEasy ? weekKindColors(context, kind).$1 : c.mu;
    // The week's kind is part of the program, the coach's while one manages it.
    final managed = watchPlanManager(ref) != null;
    return Semantics(
      button: !managed,
      child: InkWell(
        key: const Key('week_kind_control'),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: managed ? null : () => pickWeekKind(context, ref, state, week),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (kind.isEasy) ...[
                Icon(weekKindIcon(kind), size: 14, color: color),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  '${l10n.weekKindThisWeek(unit)}: ${weekKindName(l10n, kind)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.secondary.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!managed)
                Icon(Icons.expand_more_rounded, size: 16, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
