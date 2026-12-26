import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_metrics.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/zone_colors.dart';
import '../../heart_rate/strap_provider.dart';
import '../../settings/heart_zones_provider.dart';
import 'live_heart.dart';

/// Above a cardio exercise on the phone: the heart rate from the chosen
/// source (§4, P3) with its zone, in the zone's colour; nothing without one.
class HeartRateLine extends ConsumerStatefulWidget {
  const HeartRateLine({super.key});

  @override
  ConsumerState<HeartRateLine> createState() => _HeartRateLineState();
}

class _HeartRateLineState extends ConsumerState<HeartRateLine> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // A source that stops is dropped within seconds.
    _tick = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reading = liveHeartReading(ref);
    if (reading == null) return const SizedBox.shrink();
    final zone = ref.watch(heartZonesProvider)?.zoneOf(reading.bpm);
    final color = zone == null ? context.c.rd : zoneColor(zone);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        key: const Key('heart_rate_line'),
        children: [
          Icon(Icons.favorite, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            '${reading.bpm}',
            style: AppText.bodyLg.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (zone != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                l10n.watchLiveZone(zone),
                style: AppText.secondary.copyWith(color: Colors.white),
              ),
            ),
          ],
          const Spacer(),
          Text(reading.source, style: AppText.secondary),
        ],
      ),
    );
  }
}

/// The strap's heart rate over the segment just timed on the phone, as
/// details for its set; `null` without strap readings.
CardioMetrics? strapMetricsOf(WidgetRef ref) {
  final tally = ref.read(strapProvider.notifier).takeTally();
  if (tally == null) return null;
  return CardioMetrics(
    heartRate: tally.average,
    maxHeartRate: tally.max,
    zoneSeconds: tally.zoneSeconds,
  );
}
