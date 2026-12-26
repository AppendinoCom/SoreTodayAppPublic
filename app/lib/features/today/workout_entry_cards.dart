import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../domain/model/workout.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../program/program.dart';

/// The free workout that is in progress, with the way back into it. With
/// [isCompact] it is a row among other cards, not the first thing to do.
class OpenWorkoutCard extends ConsumerWidget {
  const OpenWorkoutCard({
    required this.workout,
    this.isCompact = false,
    super.key,
  });

  final Workout workout;
  final bool isCompact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final name = workout.name?.trim() ?? '';
    final title = name.isEmpty ? l10n.rtFreeWorkout : l10n.routineName(name);
    final sets = workout.exercises.fold(
      0,
      (count, exercise) => count + exercise.sets.length,
    );
    final detail = [
      DateFormat.Hm(l10n.localeName).format(workout.startedAt.toLocal()),
      l10n.setCount(sets),
    ].join(' · ');
    void resume() => continueFreeWorkout(context, ref, workout);
    if (isCompact) {
      return SurfaceCard(
        onTap: resume,
        child: Row(
          children: [
            IconTile(Icons.play_arrow_rounded, color: c.am, tint: c.aml),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(l10n.rtWorkoutInProgress),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitle.copyWith(color: c.tx),
                  ),
                  const SizedBox(height: 2),
                  Text(detail, style: AppText.caption.copyWith(color: c.mu)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
          ],
        ),
      );
    }
    return SurfaceCard(
      color: c.acl,
      borderColor: c.ac.withValues(alpha: 0.28),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Eyebrow(l10n.rtWorkoutInProgress, color: c.acd),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.detailTitle.copyWith(color: c.tx),
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: AppText.secondary.copyWith(
              color: c.acd,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: resume, child: Text(l10n.rtContinueWorkout)),
        ],
      ),
    );
  }
}
