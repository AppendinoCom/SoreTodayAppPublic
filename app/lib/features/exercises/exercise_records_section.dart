import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/records.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/formatting.dart';
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';

/// The bests of an exercise, two to a row; a tile opens the workout the
/// record was set in.
class ExerciseRecordsSection extends StatelessWidget {
  const ExerciseRecordsSection({
    required this.records,
    required this.unit,
    this.distance = DistanceUnit.km,
    super.key,
  });

  final ExerciseRecords records;
  final WeightUnit unit;
  final DistanceUnit distance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = l10n.localeName;
    String weight(num kilograms) => formatWeight(kilograms, unit, locale);
    String day(RecordEntry entry) => formatDay(entry.at, locale);
    final tiles = [
      if (records.weight case final record?)
        _tile(
          context,
          record,
          label: l10n.exRecordWeight,
          icon: Icons.fitness_center_rounded,
          value: weight(record.value),
          detail: [
            if (record.reps != null) '× ${record.reps}',
            day(record),
          ].join(' · '),
        ),
      if (records.oneRepMax case final record?)
        _tile(
          context,
          record,
          label: l10n.exRecordOneRm,
          icon: Icons.bolt_rounded,
          tint: c.am,
          value: formatEstimate(record.value, unit, locale),
          detail: [
            if (record.weight != null && record.reps != null)
              '${weight(record.weight!)} × ${record.reps}',
            day(record),
          ].join(' · '),
        ),
      if (records.reps case final record?)
        _tile(
          context,
          record,
          label: l10n.exRecordReps,
          icon: Icons.repeat_rounded,
          tint: c.bl,
          value: l10n.statReps(record.value.round()),
          detail: [
            if (record.weight != null) weight(record.weight!),
            day(record),
          ].join(' · '),
        ),
      if (records.volume case final record?)
        _tile(
          context,
          record,
          label: l10n.exRecordVolume,
          icon: Icons.stacked_bar_chart_rounded,
          tint: c.pu,
          value: formatVolume(record.value, unit, locale),
          detail: day(record),
        ),
      ..._cardioTiles(context),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.exRecords),
        for (var row = 0; row < tiles.length; row += 2)
          Padding(
            padding: EdgeInsets.only(top: row == 0 ? 0 : 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tiles[row]),
                  const SizedBox(width: 10),
                  Expanded(
                    child: row + 1 < tiles.length
                        ? tiles[row + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// The longest distance, the longest time and the fastest pace.
  List<Widget> _cardioTiles(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = l10n.localeName;
    String day(RecordEntry entry) => formatDay(entry.at, locale);
    return [
      if (records.distance case final record?)
        _tile(
          context,
          record,
          label: l10n.exRecordDistance,
          icon: Icons.directions_run_rounded,
          value: formatDistance(record.value, distance, locale),
          detail: [
            if (record.seconds != null) formatStopwatch(record.seconds!),
            day(record),
          ].join(' · '),
        ),
      if (records.pace case final record?)
        _tile(
          context,
          record,
          label: l10n.exRecordPace,
          icon: Icons.speed_rounded,
          tint: c.am,
          // Stored per kilometre, read per the lifter's unit.
          value: formatPace(
            l10n,
            record.value * distance.meters / 1000,
            distance,
          ),
          detail: [
            if (record.meters != null)
              formatDistance(record.meters!, distance, locale),
            day(record),
          ].join(' · '),
        ),
      if (records.duration case final record?)
        _tile(
          context,
          record,
          label: l10n.exRecordDuration,
          icon: Icons.timer_outlined,
          tint: c.bl,
          value: formatStopwatch(record.value.round()),
          detail: [
            if (record.meters != null)
              formatDistance(record.meters!, distance, locale),
            day(record),
          ].join(' · '),
        ),
    ];
  }

  Widget _tile(
    BuildContext context,
    RecordEntry record, {
    required String label,
    required IconData icon,
    required String value,
    required String detail,
    Color? tint,
  }) => StatTile(
    label: label,
    icon: icon,
    tint: tint,
    value: value,
    detail: detail,
    onTap: () => context.push(historyWorkoutRoute(record.workoutId)),
  );
}
