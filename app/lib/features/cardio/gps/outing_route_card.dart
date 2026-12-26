import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/gps_providers.dart';
import '../../../domain/cardio/gps/gps_route.dart';
import '../../../domain/model/workout.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import 'route_drawing.dart';

/// The route and splits of an exercise recorded with GPS, in a past
/// workout. The route is there only on the phone that recorded it; the
/// splits come with the sets everywhere. Nothing shows for an exercise
/// without either.
class OutingRouteCard extends ConsumerWidget {
  const OutingRouteCard({
    required this.workoutId,
    required this.logged,
    super.key,
  });

  final String workoutId;
  final WorkoutExercise logged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = ref.watch(distanceUnitProvider);
    final route = ref
        .watch(workoutRoutesProvider(workoutId))
        .value?[logged.exerciseId];
    final splits = route != null && !route.isEmpty
        ? _fromRoute(route, unit)
        : _fromSets(logged);
    if (route == null && splits.isEmpty) return const SizedBox.shrink();
    return Container(
      key: Key('outing_route_${logged.exerciseId}'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.bd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (route != null && !route.isEmpty) ...[
            Text(l10n.gpsRoute, style: AppText.cardTitle),
            const SizedBox(height: 8),
            RouteDrawing(route: route),
            const SizedBox(height: 12),
          ],
          if (splits.isNotEmpty) ...[
            Text(l10n.gpsSplits, style: AppText.cardTitle),
            const SizedBox(height: 4),
            for (final (i, split) in splits.indexed)
              _SplitRow(index: i, split: split, unit: unit),
          ],
        ],
      ),
    );
  }

  List<_Split> _fromRoute(GpsRoute route, DistanceUnit unit) => [
    for (final split in routeSplits(route, unit.meters))
      _Split(split.meters, split.seconds, unit.meters),
  ];

  /// The splits the last set carries, in the unit they were taken in.
  List<_Split> _fromSets(WorkoutExercise logged) {
    for (final set in logged.sets.reversed) {
      final metrics = set.cardio;
      final splits = metrics?.splits;
      final length = metrics?.splitMeters;
      if (splits == null || splits.isEmpty || length == null) continue;
      final total = logged.sets.fold<num>(0, (sum, s) => sum + (s.meters ?? 0));
      return [
        for (final (i, seconds) in splits.indexed)
          _Split(
            i == splits.length - 1 && total > 0
                ? (total - length * i).clamp(1, length).toDouble()
                : length.toDouble(),
            seconds,
            length.toDouble(),
          ),
      ];
    }
    return const [];
  }
}

class _Split {
  const _Split(this.meters, this.seconds, this.unitMeters);

  final double meters;
  final int seconds;
  final double unitMeters;
}

class _SplitRow extends StatelessWidget {
  const _SplitRow({
    required this.index,
    required this.split,
    required this.unit,
  });

  final int index;
  final _Split split;
  final DistanceUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isMile = (split.unitMeters - DistanceUnit.mi.meters).abs() < 1;
    final splitUnit = isMile ? DistanceUnit.mi : DistanceUnit.km;
    final partial = split.meters < split.unitMeters - 1;
    final label = partial
        ? formatDistance(split.meters, splitUnit, l10n.localeName)
        : isMile
        ? l10n.gpsSplitMile(index + 1)
        : l10n.gpsSplitKm(index + 1);
    final pace = split.seconds / split.meters * splitUnit.meters;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppText.bodySm.copyWith(color: c.mu)),
          ),
          Text(
            formatStopwatch(split.seconds),
            style: AppText.counter.copyWith(color: c.tx),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 96,
            child: Text(
              formatPace(l10n, pace, splitUnit),
              textAlign: TextAlign.end,
              style: AppText.counter.copyWith(color: c.mu),
            ),
          ),
        ],
      ),
    );
  }
}
