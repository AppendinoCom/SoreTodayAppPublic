import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/workout_sheet.dart';
import '../../../domain/workout_sheet/weekly_progress.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/formatting.dart' show formatNumber;
import '../../common/stats/stats_format.dart';
import '../../common/week_kind_widgets.dart';
import '../workout_controller.dart';
import '../workout_widgets.dart';
import 'tip_providers.dart';

/// "+2.5 %" among the pills of an exercise once its last working set is
/// logged: that set's weight against the same day a week earlier. A tap
/// tells both weights.
class WeeklyProgressPill extends ConsumerWidget {
  const WeeklyProgressPill({
    required this.workoutId,
    required this.sheet,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(workoutProvider(workoutId)).value;
    final history = ref.watch(workoutTipHistoryProvider(workoutId)).value;
    if (view == null || history == null) return const SizedBox.shrink();
    final progress = weeklyProgressOf(
      sheet,
      position: view.workout.position,
      earlier: history.workouts,
      weekKinds: history.weekKinds,
    );
    if (progress == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final percent = formatNumber(progress.percent, l10n.localeName);
    final label = progress.isImprovement ? '+$percent %' : '$percent %';
    final easy = progress.weekKind.isEasy;
    return ActionPill(
      key: const Key('weekly_progress'),
      // An intro or a deload week is no step back: it says what it is.
      label: easy
          ? l10n.weeklyProgressEasy(weekKindName(l10n, progress.weekKind))
          : label,
      icon: easy
          ? weekKindIcon(progress.weekKind)
          : progress.isImprovement
          ? Icons.trending_up_rounded
          : Icons.trending_down_rounded,
      color: easy
          ? weekKindColors(context, progress.weekKind).$1
          : progress.isImprovement
          ? c.gr
          : c.rd,
      onTap: () {
        final unit =
            (ref.read(prefsProvider).value ?? const AppPrefs()).weightUnit;
        String weight(num kg) => formatWeight(kg, unit, l10n.localeName);
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.weeklyProgressTitle),
            content: Text(
              l10n.weeklyProgressBody(
                progress.previousWeek,
                weight(progress.previousWeight),
                view.workout.position!.weekNumber,
                weight(progress.currentWeight),
                label,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.editClose),
              ),
            ],
          ),
        );
      },
    );
  }
}
