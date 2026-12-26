import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/workout.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/exercise_sessions.dart';
import '../../domain/stats/one_rep_max.dart';
import '../../domain/stats/records.dart';
import '../../domain/cardio/cardio_progress.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/sentence_case.dart';
import '../workout/cardio/cardio_phase_list.dart';
import '../common/exercise_media/exercise_thumbnail.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/set_lines.dart';
import '../common/stats/stats_widgets.dart';

/// Four figures of a workout side by side in one card.
class WorkoutFacts extends StatelessWidget {
  const WorkoutFacts(this.facts, {super.key});

  /// Label and value pairs.
  final List<(String label, String value)> facts;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return StatsCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (final (index, (label, value)) in facts.indexed) ...[
              if (index > 0) VerticalDivider(width: 1, color: c.bds),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          maxLines: 1,
                          style: AppText.cardTitle.copyWith(
                            color: c.tx,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        label.upperIn(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.eyebrow.copyWith(
                          color: c.mu,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One exercise of a past workout: its name, the records it set that day,
/// every set, and the note written then. The heading opens the exercise.
class PastExerciseCard extends StatelessWidget {
  const PastExerciseCard({
    required this.logged,
    required this.unit,
    required this.onOpen,
    this.exercise,
    this.records = const {},
    this.note,
    this.phases,
    super.key,
  });

  final WorkoutExercise logged;

  /// A structured cardio session's phases with what was done of each;
  /// shown in place of its sets.
  final List<CardioPhase>? phases;

  /// `null` when the exercise is no longer known.
  final Exercise? exercise;
  final WeightUnit unit;
  final VoidCallback onOpen;

  /// The records this workout set on the exercise.
  final Set<RecordKind> records;
  final ExerciseNote? note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final muscles = (exercise?.primaryMuscles ?? const <String>[])
        .map((muscle) => muscleLabel(l10n, muscle))
        .join(', ');
    final marked = _recordSets();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: StatsCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
                child: Row(
                  children: [
                    if (exercise case final exercise?) ...[
                      ExerciseThumbnail(
                        exercise: exercise,
                        width: 44,
                        height: 44,
                        radius: 10,
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise?.name ?? l10n.unknownExercise,
                            style: AppText.cardTitle.copyWith(color: c.tx),
                          ),
                          if (muscles.isNotEmpty)
                            Text(
                              muscles,
                              style: AppText.caption.copyWith(color: c.mu),
                            ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: c.li, size: 20),
                  ],
                ),
              ),
            ),
            if (records.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final kind in RecordKind.values)
                      if (records.contains(kind))
                        InfoPill(
                          _recordName(l10n, kind),
                          icon: Icons.emoji_events_rounded,
                          color: c.am,
                          tint: c.aml,
                        ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (phases case final phases?)
                    CardioPhaseGroups(
                      phases: phases,
                      keyPrefix: 'history_phase',
                    )
                  else
                    for (final set in logged.sets)
                      LoggedSetLine(
                        set: set,
                        unit: unit,
                        isRecord: marked.contains(set),
                      ),
                  if (note case final note?) _NoteBox(note.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The sets behind a weight or one-rep-max record of this workout.
  Set<LoggedSet> _recordSets() {
    if (records.isEmpty) return const {};
    final session = ExerciseSession(
      workoutId: '',
      at: DateTime(0),
      sets: logged.sets,
    );
    final best = session.oneRepMax;
    return {
      if (records.contains(RecordKind.weight)) ?session.topSet,
      if (records.contains(RecordKind.oneRepMax))
        ?session.workSets
            .where((set) => estimateOneRepMax(set.weight, set.reps) == best)
            .firstOrNull,
    };
  }
}

String _recordName(AppLocalizations l10n, RecordKind kind) => switch (kind) {
  RecordKind.weight => l10n.exRecordWeight,
  RecordKind.oneRepMax => l10n.exRecordOneRm,
  RecordKind.reps => l10n.exRecordReps,
  RecordKind.volume => l10n.exRecordVolume,
  RecordKind.distance => l10n.exRecordDistance,
  RecordKind.duration => l10n.exRecordDuration,
  RecordKind.pace => l10n.exRecordPace,
};

class _NoteBox extends StatelessWidget {
  const _NoteBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: c.aml,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).histNoteThatDay.upperIn(context),
            style: AppText.eyebrow.copyWith(color: c.am, fontSize: 10),
          ),
          const SizedBox(height: 3),
          Text(text, style: AppText.bodySm.copyWith(color: c.tx)),
        ],
      ),
    );
  }
}
