import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/cardio/cardio_catalogue.dart';
import '../../../domain/cardio/cardio_metrics.dart';
import '../../../domain/cardio/cardio_modality.dart';
import '../../../domain/cardio/cardio_plan.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/cardio/cardio_set_edit.dart';
import '../../../domain/cardio/free_session.dart';
import '../../../domain/cardio/live_session.dart';
import '../../../domain/cardio/gps/gps_prefs.dart';
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../workout_controller.dart';
import 'cardio_live_page.dart';
import 'goal_signal.dart';
import 'guided_cues.dart';
import 'heart_rate_line.dart';
import 'open_live_entry.dart';

/// Whether the sets of [sheet] are a session its timer runs, a structured
/// one or a free one with a goal, and some are still to run: then they
/// have no rows to type into, each is logged as its phase ends, and they
/// can be corrected once the workout is finished.
bool runsByTimer(ExerciseSheet sheet) {
  if (sheet.isClosed) return false;
  final lines = [
    for (final line in sheet.lines)
      if (!line.isExtra) line,
  ];
  if (lines.every((line) => line.isLogged)) return false;
  final planned = [for (final line in lines) ?line.planned];
  if (planned.length != lines.length) return false;
  if (freeGoalOf(planned) != null) return lines.length == 1;
  return segmentsOf(planned)?.length == lines.length;
}

/// What a cardio exercise gets above its sets: the segment timer when its
/// plan is a structured session, and the way to log details (incline,
/// level, heart rate) for a set or the whole of it.
class WorkoutCardioPanel extends ConsumerWidget {
  const WorkoutCardioPanel({
    required this.workoutId,
    required this.sheet,
    required this.view,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final WorkoutView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(workoutProvider(workoutId).notifier);
    final lines = [
      for (final line in sheet.lines)
        if (!line.isExtra) line,
    ];
    final exercise = view.exercises[sheet.exerciseId];
    final modality =
        (exercise == null ? null : modalityOfExercise(exercise)) ??
        CardioModality.outdoorRun;
    final planned = [for (final line in lines) ?line.planned];
    final goal = planned.length == lines.length ? freeGoalOf(planned) : null;
    final segments = goal != null
        ? [_openSegment(planned.single.cardio!)]
        : segmentsOf(planned);
    final logged = [
      for (final (i, line) in sheet.lines.indexed)
        if (line.isLogged) i,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!view.isFinished) const HeartRateLine(),
        if (segments != null &&
            segments.length == lines.length &&
            (segments.length > 1 ||
                segments.any((s) => s.target.guide != null)) &&
            !view.isFinished)
          GuidedCues(
            workoutId: workoutId,
            clockKey: '$workoutId/${sheet.key}',
            segments: segments,
          ),
        if (segments != null &&
            segments.length == lines.length &&
            !view.isFinished)
          CardioSegmentPanel(
            clockKey: '$workoutId/${sheet.key}',
            segments: segments,
            modality: modality,
            isRunWalk: isRunWalkPlan(segments),
            gps: modality.tracksGps
                ? GpsTarget(workoutId: workoutId, exerciseId: sheet.exerciseId)
                : null,
            goal: goal,
            onGoalReached: () => signalGoalReached(ref),
            onOpenLive: () => _openLive(context),
            isLogged: (i) => lines[i].isLogged,
            onSegmentDone: (i, seconds, gps) => controller.logSet(
              sheet,
              lines[i],
              _withHeart(
                gps == null
                    ? SetEntry(
                        seconds: seconds,
                        meters: goal != null
                            ? goal.meters
                            : segments[i].seconds == null
                            ? segments[i].meters
                            : null,
                      )
                    : _gpsEntry(seconds, gps),
                strapMetricsOf(ref),
              ),
            ),
          ),
        if (!view.isFinished &&
            runsOpenLive([for (final l in lines) l.planned]))
          OpenLiveEntry(
            workoutId: workoutId,
            sheet: sheet,
            onOpen: () => _openLive(context),
          ),
        if (logged.isNotEmpty && !view.isFinished)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('cardio_details'),
              icon: const Icon(Icons.monitor_heart_outlined, size: 18),
              label: Text(l10n.cardioDetails),
              onPressed: () => showCardioDetailsSheet(
                context,
                modality: modality,
                logged: logged,
                onSave: (segment, metrics) => controller.write(
                  () => _save(ref, segment, metrics, logged),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _openLive(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CardioLivePage(workoutId: workoutId, sheetKey: sheet.key),
    ),
  );

  /// The one segment of a free session as its timer runs it: open, so it
  /// never ends by itself, even at its goal.
  CardioSegment _openSegment(CardioTarget target) =>
      CardioSegment(target: target);

  /// [entry] with the strap's heart rate over its segment added.
  SetEntry _withHeart(SetEntry entry, CardioMetrics? heart) {
    if (heart == null) return entry;
    return SetEntry(
      seconds: entry.seconds,
      meters: entry.meters,
      cardio: mergeMetrics(entry.cardio, heart),
    );
  }

  /// A segment as GPS measured it: its distance, and its climb and the
  /// outing's splits as details.
  SetEntry _gpsEntry(int seconds, SegmentGps gps) {
    final metrics = CardioMetrics(
      elevation: gps.climb >= 1 ? gps.climb.round() : null,
      splits: gps.splits == null || gps.splits!.isEmpty ? null : gps.splits,
      splitMeters: gps.splits == null || gps.splits!.isEmpty
          ? null
          : gps.splitMeters,
    );
    return SetEntry(
      seconds: seconds,
      meters: gps.meters.round(),
      cardio: metrics.isEmpty ? null : metrics,
    );
  }

  Future<void> _save(
    WidgetRef ref,
    int? segment,
    CardioMetrics metrics,
    List<int> logged,
  ) async {
    final now = ref.read(clockProvider)();
    final targets = segment == null ? logged : [segment];
    final spread = segment == null
        ? spreadOverSession(metrics, targets.length)
        : [metrics];
    final repository = ref.read(workoutRepositoryProvider);
    for (final (i, index) in targets.indexed) {
      final set = sheet.lines[index].logged;
      if (set == null) continue;
      await repository.logSet(
        workoutId,
        exerciseId: sheet.exerciseId,
        slotId: sheet.slotId,
        set: withCardioMetrics(set, spread[i], now),
      );
    }
  }
}
