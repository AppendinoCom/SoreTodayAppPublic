import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_modality.dart';
import '../../../domain/cardio/gps/gps_recorder.dart';
import '../../../domain/cardio/gps/location_source.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import 'gps_choice.dart';
import 'gps_sessions.dart';

/// What GPS measures while an outing records: distance, moving time,
/// current and average pace (or speed on a ride), climb, and the state of
/// the signal.
class GpsLive extends ConsumerWidget {
  const GpsLive({
    required this.session,
    required this.modality,
    required this.now,
    this.onByHand,
    super.key,
  });

  final GpsSession session;
  final CardioModality modality;
  final DateTime now;
  final VoidCallback? onByHand;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = ref.watch(distanceUnitProvider);
    final recorder = session.recorder;
    final bySpeed = modality == CardioModality.outdoorCycle;
    String rate(double? speed) {
      if (speed == null || speed < 0.3) return '–';
      return bySpeed
          ? formatSpeed(l10n, speed * 3.6 / unit.meters * 1000, unit)
          : formatPace(l10n, unit.meters / speed, unit);
    }

    final problem = session.problem;
    return Column(
      key: const Key('gps_live'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (session.isLive) ...[
          _Signal(recorder: recorder, now: now),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            _Stat(
              key: const Key('gps_distance'),
              label: l10n.gpsDistance,
              value: formatDistance(recorder.meters, unit, l10n.localeName),
              big: true,
            ),
            _Stat(
              label: l10n.gpsMovingTime,
              value: formatStopwatch(recorder.movingSeconds(now).floor()),
              big: true,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _Stat(
              label: bySpeed ? l10n.gpsSpeed : l10n.gpsPace,
              value: rate(recorder.currentSpeed()),
            ),
            _Stat(
              label: bySpeed ? l10n.gpsAvgSpeed : l10n.gpsAvgPace,
              value: rate(recorder.averageSpeed(now)),
            ),
            _Stat(
              label: l10n.gpsClimb,
              value: l10n.gpsMeters(recorder.climb.round()),
            ),
          ],
        ),
        if (problem != null)
          GpsProblem(
            text: problem == LocationProblem.noBackground
                ? l10n.gpsNoBackground
                : l10n.gpsLost,
            onByHand: onByHand,
          ),
        Divider(color: c.divider, height: 20),
      ],
    );
  }
}

class _Signal extends StatelessWidget {
  const _Signal({required this.recorder, required this.now});

  final GpsRecorder recorder;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final (text, color) = recorder.status == GpsStatus.autoPaused
        ? (l10n.gpsAutoPaused, c.am)
        : recorder.lastFix == null
        ? (l10n.gpsWaiting, c.mu)
        : !recorder.hasSignal(now)
        ? (l10n.gpsWeak, c.rd)
        : (l10n.gpsOk, c.gr);
    return Row(
      children: [
        Icon(Icons.gps_fixed_rounded, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          key: const Key('gps_signal'),
          style: AppText.caption.copyWith(color: color),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.big = false,
    super.key,
  });

  final String label;
  final String value;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption.copyWith(color: c.mu)),
          Text(
            value,
            style: (big ? AppText.section : AppText.cardTitleSm).copyWith(
              color: c.tx,
              fontFamily: AppFonts.mono,
              fontSize: big ? 22 : null,
            ),
          ),
        ],
      ),
    );
  }
}
