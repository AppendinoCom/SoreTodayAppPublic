import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/exercise_sessions.dart';
import '../../domain/stats/rep_records.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart' show formatDay;
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';

/// The heaviest weight for each number of reps, 1 to 12: what the lifter
/// has actually done, beside the estimate of the one-rep max card. Absent
/// until a set with weight and reps is logged.
class ExerciseRepRecordsCard extends StatelessWidget {
  const ExerciseRepRecordsCard({
    required this.sessions,
    required this.unit,
    super.key,
  });

  final List<ExerciseSession> sessions;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final records = repRecordsOf(sessions);
    if (records.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.exRepRecords),
        StatsCard(
          key: const ValueKey('rep_records'),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, record) in records.indexed) ...[
                if (i > 0) Divider(height: 1, color: c.divider),
                _Row(record: record, unit: unit),
              ],
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.exRepRecordsHint,
                  style: AppText.caption.copyWith(color: c.li),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.record, required this.unit});

  final RepRecord record;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = l10n.localeName;
    final from = record.setReps > record.reps
        ? l10n.exRepRecordFrom(record.setReps)
        : null;
    final numbers = AppText.bodySm.copyWith(
      color: c.tx,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              l10n.statReps(record.reps),
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ),
          Text(formatWeight(record.weight, unit, locale), style: numbers),
          const Spacer(),
          Flexible(
            flex: 4,
            child: Text(
              [?from, formatDay(record.at, locale)].join(' · '),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
        ],
      ),
    );
  }
}
