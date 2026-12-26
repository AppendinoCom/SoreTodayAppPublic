import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/stats/muscle_progress.dart';
import '../../domain/stats/strength_trend.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import '../history/insights/volume_widgets.dart';
import 'progress_text.dart';

/// Opens one muscle's progress: its status and reason, each of its lifts
/// earlier against recent (a tap opens the exercise), and its weekly sets.
Future<void> showMuscleProgressSheet(
  BuildContext context,
  MuscleProgress progress,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => _MuscleSheet(progress: progress),
);

class _MuscleSheet extends ConsumerWidget {
  const _MuscleSheet({required this.progress});

  final MuscleProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final locale = l10n.localeName;
    final color = statusColor(c, progress.status);
    return ListView(
      key: Key('muscle_progress_sheet_${progress.muscle}'),
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                muscleLabel(l10n, progress.muscle),
                style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
              ),
            ),
            InfoPill(statusLabel(l10n, progress.status), color: color),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          muscleReason(l10n, progress, exercises, unit),
          style: AppText.secondary.copyWith(color: c.tx),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.pgMuscleSheetSets(
            formatSets(progress.earlierSetsPerWeek, locale),
            formatSets(progress.recentSetsPerWeek, locale),
          ),
          style: AppText.caption.copyWith(color: c.mu),
        ),
        if (progress.lifts.isNotEmpty) ...[
          SectionHeader(l10n.pgMuscleSheetLifts),
          for (final lift in progress.lifts)
            LiftRow(
              inSheet: true,
              lift: lift,
              name: exercises[lift.exerciseId]?.name ?? lift.exerciseId,
              line:
                  '${formatBestSet(l10n, lift.earlier, unit)} → '
                  '${formatBestSet(l10n, lift.recent, unit)}',
            ),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.pgMuscleSheetNote,
          style: AppText.caption.copyWith(color: c.mu),
        ),
      ],
    );
  }
}

/// One lift: its name, its best set before and now, and the change.
class LiftRow extends StatelessWidget {
  const LiftRow({
    required this.lift,
    required this.name,
    required this.line,
    this.inSheet = false,
    super.key,
  });

  /// The row sits in a sheet, which closes before the exercise opens.
  final bool inSheet;
  final ExerciseTrend lift;
  final String name;
  final String line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final color = switch (lift.direction) {
      StrengthDirection.up => c.gr,
      StrengthDirection.down => c.rd,
      StrengthDirection.flat => c.mu,
    };
    return InkWell(
      key: Key('lift_row_${lift.exerciseId}'),
      onTap: () {
        final router = GoRouter.of(context);
        if (inSheet) Navigator.of(context).pop();
        router.push(exerciseRoute(lift.exerciseId));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(
                      color: c.tx,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatChange(l10n, lift.change),
              style: AppText.counter.copyWith(color: color),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: c.li),
          ],
        ),
      ),
    );
  }
}
