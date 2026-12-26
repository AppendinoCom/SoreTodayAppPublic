import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/body_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/body/measurement.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'body_weight_text.dart';
import 'measurement_detail.dart';
import 'measurement_sheet.dart';
import 'measurement_text.dart';
import '../common/glass/glass.dart';

/// The measurements tab of the Body screen: the latest value of every kind
/// with its last change; a kind opens its chart and history.
class MeasurementsTab extends ConsumerWidget {
  const MeasurementsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measurements = ref.watch(measurementsProvider);
    return measurements.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          LoadFailed(onRetry: () => ref.invalidate(measurementsProvider)),
      data: (measurements) => _List(measurements: measurements),
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.measurements});

  final List<Measurement> measurements;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final latest = latestByKind(measurements);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28).underBars(context),
      children: [
        FilledButton.icon(
          key: const Key('measure_log'),
          onPressed: () => showMeasurementSheet(context),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(l10n.measureLog),
        ),
        if (measurements.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
            child: Text(
              l10n.measureEmpty,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ),
        const SizedBox(height: 14),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (index, kind) in MeasurementKind.values.indexed) ...[
                if (index > 0) Divider(height: 1, indent: 16, color: c.divider),
                _KindRow(
                  kind: kind,
                  latest: latest[kind],
                  change: latestChange(measurements, kind),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _KindRow extends ConsumerWidget {
  const _KindRow({required this.kind, this.latest, this.change});

  final MeasurementKind kind;
  final Measurement? latest;
  final double? change;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final latest = this.latest;
    final change = this.change;
    return InkWell(
      key: Key('measure_kind_${kind.wire}'),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => MeasurementDetailScreen(kind: kind),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    measurementName(l10n, kind),
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  if (latest != null)
                    Text(
                      weighInDay(l10n, latest.day, today),
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                ],
              ),
            ),
            if (change != null) ...[
              Text(
                measurementChangeLabel(l10n, kind, unit, change),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
              const SizedBox(width: 12),
            ],
            Text(
              latest == null
                  ? l10n.measureNever
                  : measurementLabel(l10n, kind, unit, latest.value),
              style: latest == null
                  ? AppText.secondary.copyWith(color: c.li)
                  : AppText.cardTitleSm.copyWith(color: c.tx),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
          ],
        ),
      ),
    );
  }
}
