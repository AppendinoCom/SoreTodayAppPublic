import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/heart_zones.dart';
import '../../../domain/heart_rate/heart_rate_choice.dart';
import '../../../domain/watch/watch_live.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../../settings/heart_zones_provider.dart';
import 'live_heart.dart';

/// The heart as the live view shows it now: the reading, the zones, the
/// zone it is in and that zone's colour, the time in that zone and the
/// average (from the watch, else the phone's own count), and whether the
/// zones are estimated.
typedef LiveHeartNow = ({
  HeartReading? reading,
  HeartZones zones,
  int? zone,
  Color color,
  int? inZone,
  int? average,
  bool assumed,
});

/// [LiveHeartNow] of the session [sessionKey], with [live] the watch's
/// fresh state.
LiveHeartNow liveHeartNow(
  BuildContext context,
  WidgetRef ref,
  String sessionKey,
  WatchLive? live,
) {
  final zones = ref.watch(liveHeartZonesProvider);
  final reading = liveHeartReading(ref);
  final bpm = reading?.bpm;
  final zone = bpm == null ? null : zones.zoneOf(bpm);
  final tracker = ref.watch(liveZoneTrackersProvider)[sessionKey];
  return (
    reading: reading,
    zones: zones,
    zone: zone,
    color: zone == null ? context.c.li : zoneColor(zone),
    inZone: zone == null
        ? null
        : live?.zoneSeconds?[zone - 1] ?? tracker?.secondsIn(zone),
    average: live?.average ?? tracker?.average,
    assumed: ref.watch(heartZonesProvider) == null,
  );
}

/// Time in the zone and the average heart rate as a pair.
Widget liveHeartStats(BuildContext context, LiveHeartNow heart) {
  final l10n = AppLocalizations.of(context);
  final inZone = heart.inZone;
  final average = heart.average;
  return StatPair(
    left: LiveStat(
      key: const Key('live_time_in_zone'),
      label: l10n.cardioLiveTimeInZone,
      value: inZone == null ? '--' : liveClock(inZone),
      color: heart.zone == null ? null : heart.color,
    ),
    right: LiveStat(
      key: const Key('live_average'),
      label: l10n.cardioLiveAverage,
      value: average == null ? '--' : '$average ${l10n.cardioLiveBpm}',
    ),
  );
}

/// The small heart in the zone's colour and `Heart Rate`, centred.
class HeartLabel extends StatelessWidget {
  const HeartLabel({required this.color, required this.text, super.key});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.favorite_rounded, color: color, size: 20),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          style: AppText.cardTitleSm.copyWith(color: context.c.mu),
        ),
      ),
    ],
  );
}

/// The heart rate, very large, with `BPM` beside it; `--` without one.
/// With a [heartColor], a heart in it before the figure.
class HeartFigure extends StatelessWidget {
  const HeartFigure({
    required this.bpm,
    this.size = 112,
    this.heartColor,
    super.key,
  });

  final int? bpm;

  /// The figure's font size.
  final double size;
  final Color? heartColor;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final heart = heartColor;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          if (heart != null) ...[
            Icon(Icons.favorite_rounded, color: heart, size: size * 0.26),
            const SizedBox(width: 8),
          ],
          Text(
            bpm?.toString() ?? '--',
            key: const Key('live_heart_rate'),
            style: AppText.big.copyWith(
              fontSize: size,
              height: 1.1,
              letterSpacing: bpm == null ? 6 : -size / 28,
              color: bpm == null ? c.li : c.tx,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            AppLocalizations.of(context).cardioLiveBpm,
            style: AppText.section.copyWith(
              color: c.mu,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Two figures side by side, of equal width, with a hairline between.
class StatPair extends StatelessWidget {
  const StatPair({required this.left, required this.right, super.key});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: left),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: VerticalDivider(width: 1, thickness: 1, color: context.c.bds),
        ),
        Expanded(child: right),
      ],
    ),
  );
}

/// The estimated-zones note: small, quiet, at the foot of the page.
class LiveNote extends StatelessWidget {
  const LiveNote({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 1, right: 6),
        child: Icon(Icons.info_outline_rounded, size: 14, color: context.c.li),
      ),
      Flexible(
        child: Text(text, style: AppText.caption.copyWith(color: context.c.li)),
      ),
    ],
  );
}
