import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'workout_controller.dart';

/// Shown at the top of a paused workout: its clock and rest stand still
/// until the lifter goes on (or logs a set).
class WorkoutPausedCard extends ConsumerWidget {
  const WorkoutPausedCard({required this.workoutId, super.key});

  final String workoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        key: const Key('workout_paused_card'),
        padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
        decoration: BoxDecoration(
          color: c.ac.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        child: Row(
          children: [
            Icon(Icons.pause_circle_rounded, size: 22, color: c.ac),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.workoutPaused,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  Text(
                    l10n.workoutPausedBody,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              key: const Key('workout_resume'),
              // The theme's buttons span the width; this one sits in a row.
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () =>
                  ref.read(workoutProvider(workoutId).notifier).resume(),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: Text(l10n.workoutResume),
            ),
          ],
        ),
      ),
    );
  }
}
