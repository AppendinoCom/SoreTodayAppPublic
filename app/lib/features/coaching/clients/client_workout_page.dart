import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/coaching/client_workout_detail.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/cardio_text.dart';
import '../../common/formatting.dart';
import '../../common/glass/glass.dart';
import '../../common/stats/stats_format.dart';
import '../../program/run_widgets.dart';
import 'coach_clients_page.dart';

/// One workout of a client, read only: exercises with their sets, the
/// records it holds, the totals and the client's note.
class ClientWorkoutPage extends ConsumerWidget {
  const ClientWorkoutPage({
    required this.clientId,
    required this.workoutId,
    super.key,
  });

  final String clientId;
  final String workoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = (clientId: clientId, id: workoutId);
    final loaded = ref.watch(clientWorkoutProvider(item));
    final shown = shownWhileLoading(
      loaded,
      ref.read(coachCacheProvider).get<ClientWorkoutDetail>(('workout', item)),
    );
    final workout = shown?.value;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(l10n.routineName(workout?.title ?? l10n.clientWorkout)),
      ),
      body: Builder(
        builder: (context) => ListView(
          key: const ValueKey('client_workout_page'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24).underBars(context),
          children: switch (loaded) {
            _ when shown != null => [
              if (shown.offline) ...[
                OfflineNote(empty: workout == null),
                const SizedBox(height: 16),
              ],
              if (shown.refreshing) const RefreshingLine(),
              if (workout != null) ..._workout(context, ref, workout),
            ],
            AsyncError() => [
              const SizedBox(height: 80),
              LoadFailed(
                onRetry: () => ref.invalidate(clientWorkoutProvider(item)),
              ),
            ],
            _ => const [
              SizedBox(height: 80),
              Center(child: CircularProgressIndicator()),
            ],
          },
        ),
      ),
    );
  }

  List<Widget> _workout(
    BuildContext context,
    WidgetRef ref,
    ClientWorkoutDetail workout,
  ) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final catalogue = ref.watch(exerciseCatalogueProvider).value ?? const {};
    String name(String id) =>
        catalogue[id]?.name ?? workout.names[id] ?? l10n.clientExercise;
    final duration = workout.durationSeconds;
    final facts = [
      DateFormat.yMMMEd(l10n.localeName)
          .add_Hm()
          .format(workout.startedAt.toLocal()),
      if (workout.completedAt == null) l10n.clientWorkoutOpen,
      if (duration != null && duration > 0)
        formatDuration(l10n, Duration(seconds: duration)),
      if (workout.workSets > 0) l10n.clientWorkSets(workout.workSets),
      if ((workout.volume ?? 0) > 0)
        formatVolume(workout.volume!, unit, l10n.localeName),
    ];
    return [
      Text(facts.join(' · '), style: AppText.secondary.copyWith(color: c.mu)),
      if (workout.note case final note?) ...[
        const SizedBox(height: 12),
        SurfaceCard(
          key: const ValueKey('client_workout_note'),
          color: c.acl,
          child: Text(note, style: AppText.bodySm.copyWith(color: c.tx)),
        ),
      ],
      if (workout.records.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(
          l10n.coachRecords(workout.records.length),
          key: const ValueKey('client_workout_records'),
          style: AppText.cardTitleSm.copyWith(color: c.am),
        ),
      ],
      const SizedBox(height: 16),
      for (final exercise in workout.exercises) ...[
        _ExerciseCard(
          name: name(exercise.exerciseId),
          exercise: exercise,
          records: workout.recordsOf(exercise.exerciseId),
          unit: unit,
        ),
        const SizedBox(height: 12),
      ],
    ];
  }
}

class _ExerciseCard extends ConsumerWidget {
  const _ExerciseCard({
    required this.name,
    required this.exercise,
    required this.records,
    required this.unit,
  });

  final String name;
  final ClientExercise exercise;
  final List<WorkoutRecord> records;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final distance = ref.watch(distanceUnitProvider);
    var working = 0;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: AppText.cardTitle.copyWith(color: c.tx)),
          if (exercise.skipped)
            Text(
              l10n.clientExerciseSkipped,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          for (final record in records)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(Icons.emoji_events_outlined, size: 16, color: c.am),
                  const SizedBox(width: 6),
                  Text(
                    _recordName(l10n, record.kind),
                    style: AppText.caption.copyWith(color: c.am),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          for (final set in exercise.sets)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      set.warmup ? 'W' : '${++working}',
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _setText(l10n, set, unit, distance),
                      style: AppText.bodySm.copyWith(color: c.tx),
                    ),
                  ),
                  if (set.rir case final rir?)
                    Text(
                      l10n.clientSetRir(formatNumber(rir, l10n.localeName)),
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                ],
              ),
            ),
          if (exercise.sets.isEmpty)
            Text(
              l10n.clientNoSets,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
        ],
      ),
    );
  }
}

String _setText(
  AppLocalizations l10n,
  ClientSet set,
  WeightUnit unit,
  DistanceUnit distance,
) {
  if (set.meters != null) {
    return cardioDone(l10n, set.seconds, set.meters, distance);
  }
  final weight =
      set.weightText ??
      (set.weight == null
          ? null
          : formatWeight(set.weight!, unit, l10n.localeName));
  final reps = set.reps;
  if (weight == null) {
    if (reps != null) return l10n.statReps(reps);
    final seconds = set.seconds;
    return seconds == null ? '–' : formatStopwatch(seconds);
  }
  return reps == null ? weight : '$weight × $reps';
}

String _recordName(AppLocalizations l10n, RecordKind kind) => switch (kind) {
  RecordKind.heaviestWeight => l10n.clientRecordHeaviest,
  RecordKind.bestOneRepMax => l10n.clientRecordOneRepMax,
  RecordKind.mostReps => l10n.clientRecordReps,
  RecordKind.bestSessionVolume => l10n.clientRecordVolume,
  RecordKind.longestSeconds => l10n.clientRecordTime,
  RecordKind.longestMeters => l10n.clientRecordDistance,
};
