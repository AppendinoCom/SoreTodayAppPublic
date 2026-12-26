import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/stats/records_board.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart' show modalityIcon, modalityLabel;
import '../../common/cardio_text.dart';
import '../../common/formatting.dart';
import '../../common/stats/stats_format.dart';
import '../../common/stats/stats_widgets.dart';

/// One exercise's best lifts: heaviest, best estimated 1RM, most reps.
class LiftRecordsCard extends ConsumerWidget {
  const LiftRecordsCard({required this.bests, super.key});

  final LiftBests bests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    String weight(num kg) => formatWeight(kg, unit, locale);
    return _RecordsCard(
      key: Key('record_lift_${bests.exerciseId}'),
      title: bests.name,
      icon: Icons.fitness_center_rounded,
      exerciseId: bests.exerciseId,
      rows: [
        if (bests.weight case final r?)
          _row(l10n.exRecordWeight, weight(r.value), r.at, locale, r.reps),
        if (bests.oneRepMax case final r?)
          _row(
            l10n.exRecordOneRm,
            formatEstimate(r.value, unit, locale),
            r.at,
            locale,
          ),
        if (bests.reps case final r?)
          _row(
            l10n.exRecordReps,
            r.weight == null
                ? l10n.statReps(r.value.round())
                : '${r.value.round()} × ${weight(r.weight!)}',
            r.at,
            locale,
          ),
      ],
    );
  }

  (String, String, String) _row(
    String label,
    String value,
    DateTime at,
    String locale, [
    int? reps,
  ]) => (label, reps == null ? value : '$value × $reps', formatDay(at, locale));
}

/// One activity's bests: longest, farthest, fastest pace.
class CardioRecordsCard extends ConsumerWidget {
  const CardioRecordsCard({required this.bests, super.key});

  final CardioBests bests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final unit = ref.watch(distanceUnitProvider);
    String day(CardioBest b) => formatDay(b.at, locale);
    return _RecordsCard(
      key: Key('record_cardio_${bests.modality.name}'),
      title: modalityLabel(l10n, bests.modality),
      icon: modalityIcon(bests.modality),
      exerciseId: bests.exerciseId,
      rows: [
        if (bests.longest case final b?)
          (l10n.cardioStatsLongest, formatStopwatch(b.seconds), day(b)),
        if (bests.farthest case final b?)
          (
            l10n.cardioStatsFarthest,
            formatDistance(b.meters, unit, locale),
            day(b),
          ),
        if (bests.fastest case final b?)
          (
            l10n.exRecordPace,
            // Stored per kilometre, read per the lifter's unit.
            formatPace(l10n, b.pace! * unit.fromMeters(1000), unit),
            day(b),
          ),
      ],
    );
  }
}

/// A card of best values, one row each (`Heaviest   85 kg   9 Dec`); a
/// tap opens the exercise's history.
class _RecordsCard extends StatelessWidget {
  const _RecordsCard({
    required this.title,
    required this.icon,
    required this.exerciseId,
    required this.rows,
    super.key,
  });

  final String title;
  final IconData icon;
  final String exerciseId;

  /// Label, value and day.
  final List<(String, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return StatsCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      onTap: () => context.push(exerciseRoute(exerciseId)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: c.am),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitleSm.copyWith(
                    color: c.tx,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
            ],
          ),
          const SizedBox(height: 6),
          for (final (label, value, day) in rows)
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 4),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(label, style: AppText.secondary.copyWith(color: c.mu)),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: value,
                          style: AppText.secondary.copyWith(
                            color: c.tx,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: '  $day',
                          style: AppText.secondary.copyWith(color: c.li),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The search above the records, by exercise or activity name.
class RecordsSearchField extends StatelessWidget {
  const RecordsSearchField({
    required this.controller,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.option),
      borderSide: BorderSide(color: c.bds),
    );
    return TextField(
      key: const Key('records_search'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppText.bodyLg.copyWith(color: c.tx),
      decoration: InputDecoration(
        hintText: l10n.recSearchHint,
        isDense: true,
        fillColor: c.card,
        enabledBorder: border,
        border: border,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        prefixIcon: Icon(Icons.search_rounded, color: c.mu, size: 20),
      ),
    );
  }
}
