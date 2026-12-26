import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';

/// A cardio workout is in progress: the way back into it.
class CardioContinueCard extends StatelessWidget {
  const CardioContinueCard({required this.workoutId, super.key});

  final String workoutId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return StatsCard(
      key: const Key('cardio_continue'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.rtWorkoutInProgress,
            style: AppText.section.copyWith(color: c.tx),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.dtInProgressBody,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('cardio_continue_button'),
              onPressed: () => context.push(workoutRoute(workoutId)),
              child: Text(l10n.rtContinueWorkout),
            ),
          ),
        ],
      ),
    );
  }
}
