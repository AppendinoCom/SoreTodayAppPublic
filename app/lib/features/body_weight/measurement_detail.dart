import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;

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
import 'day_value_chart.dart';
import 'measurement_sheet.dart';
import 'measurement_text.dart';
import '../common/glass/glass.dart';
import '../common/notice/notice.dart';

/// One kind of measurement: its chart and every entry to change or delete.
class MeasurementDetailScreen extends ConsumerWidget {
  const MeasurementDetailScreen({required this.kind, super.key});

  final MeasurementKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final history = historyOf(
      ref.watch(measurementsProvider).value ?? const [],
      kind,
    );
    final today = CalendarDay.of(ref.watch(clockProvider)());
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(measurementName(l10n, kind))),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28).underBars(context),
          children: [
            if (history.length >= 2)
              SurfaceCard(
                padding: const EdgeInsets.fromLTRB(8, 18, 18, 8),
                child: DayValueChart(
                  points: [
                    for (final m in history)
                      (m.day, shownValue(kind, unit, m.value)),
                  ],
                  formatValue: (shown) =>
                      '${NumberFormat('0.0', l10n.localeName).format(shown)} ${measurementUnit(kind, unit)}',
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  l10n.measureChartNeedsTwo,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
              child: Text(
                l10n.measureHistory,
                style: AppText.section.copyWith(color: c.tx),
              ),
            ),
            if (history.isNotEmpty)
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (index, m) in history.reversed.indexed) ...[
                      if (index > 0)
                        Divider(height: 1, indent: 16, color: c.divider),
                      _EntryRow(measurement: m, today: today),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.measurement, required this.today});

  final Measurement measurement;
  final CalendarDay today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    return InkWell(
      key: Key('measure_entry_${measurement.day}'),
      onTap: () => _edit(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                weighInDay(l10n, measurement.day, today),
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
            ),
            Text(
              measurementLabel(l10n, measurement.kind, unit, measurement.value),
              style: AppText.cardTitleSm.copyWith(color: c.tx),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final repository = ref.read(bodyMeasurementRepositoryProvider);
    final deleted = await showMeasurementSheet(
      context,
      measurement: measurement,
    );
    if (deleted != true) return;
    notices.undo(
      l10n.measureDeleted,
      onUndo: () => repository.save(measurement),
    );
  }
}
