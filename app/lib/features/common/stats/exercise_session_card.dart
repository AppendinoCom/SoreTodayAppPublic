import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../domain/model/program.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../domain/stats/exercise_sessions.dart';
import '../../../domain/stats/records.dart';
import '../../../domain/stats/workout_names.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'set_lines.dart';
import 'stats_format.dart';
import 'stats_widgets.dart';

/// One workout of an exercise's history: when and where in the program it
/// was, and every set. Opens the workout.
class ExerciseSessionCard extends StatelessWidget {
  const ExerciseSessionCard({
    required this.session,
    required this.records,
    required this.programs,
    required this.unit,
    required this.now,
    this.opensWorkout = true,
    super.key,
  });

  final ExerciseSession session;

  /// Whether a tap opens the workout; not from a sheet over a workout in
  /// progress, which the lifter only glances at.
  final bool opensWorkout;

  /// The exercise's bests, to mark the sets that hold them.
  final ExerciseRecords records;
  final Map<String, Program> programs;
  final WeightUnit unit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final position = session.position;
    final where = [
      if (position != null) positionLabel(l10n, position),
      ?(programDayName(programs, position) ?? _named(session.name)),
    ].join(' · ');
    final holders = [
      for (final record in [records.weight, records.oneRepMax])
        if (record?.workoutId == session.workoutId) record,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: StatsCard(
        onTap: opensWorkout
            ? () => context.push(historyWorkoutRoute(session.workoutId))
            : null,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatLongDay(session.at, l10n.localeName),
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                ),
                // The date is already the title; only "3 days ago" adds to it.
                if (recentDay(l10n, session.at, now) case final recent?)
                  Text(recent, style: AppText.caption.copyWith(color: c.mu)),
                if (opensWorkout)
                  Icon(Icons.chevron_right_rounded, color: c.li, size: 18),
              ],
            ),
            if (where.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  where,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: c.acd),
                ),
              ),
            const SizedBox(height: 6),
            for (final set in session.sets)
              LoggedSetLine(
                set: set,
                unit: unit,
                isRecord: holders.any((record) => isRecordSet(set, record)),
              ),
          ],
        ),
      ),
    );
  }
}

String? _named(String? name) {
  final trimmed = name?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
