import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/readiness.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';

/// The warnings of a morning (board R1, R2): each signal with its value,
/// its normal range and the points it takes off; *None last night* when
/// none fires.
class ReadinessWarningsCard extends StatelessWidget {
  const ReadinessWarningsCard({required this.warnings, super.key});

  final Warnings warnings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    if (warnings.fired == 0) {
      return StatsCard(
        key: const Key('readiness_warnings_none'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.check_rounded, size: 20, color: c.acd),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.rdNoneLastNight,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  Text(
                    l10n.rdNoneBody,
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return StatsCard(
      key: const Key('readiness_warnings'),
      child: Column(
        children: [
          for (final (i, warning) in warnings.all.indexed) ...[
            if (i > 0) Divider(height: 20, color: c.divider),
            _WarningRow(warning: warning),
          ],
        ],
      ),
    );
  }
}

class _WarningRow extends StatelessWidget {
  const _WarningRow({required this.warning});

  final ReadinessWarning warning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final one = NumberFormat('0.0', l10n.localeName);
    final signed = NumberFormat('+0.0;–0.0', l10n.localeName);
    final range = warning.baseline.normalRange!;
    final (icon, title) = switch (warning.signal) {
      WarningSignal.breathing => (
        Icons.air_rounded,
        l10n.rdBreathing(one.format(warning.value)),
      ),
      WarningSignal.temperature => (
        Icons.thermostat_rounded,
        l10n.rdTemperatureAbove(signed.format(warning.fromMean)),
      ),
      WarningSignal.spo2 => (
        Icons.water_drop_outlined,
        l10n.rdSpo2(one.format(warning.value)),
      ),
    };
    final fired = warning.fired;
    return Row(
      key: ValueKey('readiness_warning_${warning.signal.name}'),
      children: [
        Icon(icon, size: 20, color: fired ? c.am : c.mu),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.cardTitleSm.copyWith(color: c.tx)),
              Text(
                l10n.rdNormalRange(
                  one.format(range.low),
                  one.format(range.high),
                ),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ],
          ),
        ),
        Text(
          fired ? '–${one.format(warning.pointsOff)}' : '0',
          style: AppText.cardTitleSm.copyWith(color: fired ? c.am : c.mu),
        ),
      ],
    );
  }
}
