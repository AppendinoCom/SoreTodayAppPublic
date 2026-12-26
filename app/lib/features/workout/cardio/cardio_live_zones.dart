import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/segment_clock.dart';
import '../../../domain/watch/watch_live.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import 'guided_band.dart';
import 'guided_cues.dart';
import 'live_heart_parts.dart';

/// The live view's heart page: the heart rate as the hero, centred, the
/// zone row under it, then time in the zone and the average as a pair.
/// The page fills the screen and scrolls only when the text is large.
class CardioLiveZones extends ConsumerWidget {
  const CardioLiveZones({
    required this.sessionKey,
    required this.live,
    required this.bottomInset,
    this.clock,
    this.now,
    super.key,
  });

  final String sessionKey;
  final WatchLive? live;

  /// The session's clock and the time now: a guided session shows its
  /// segment's target above the heart rate.
  final SegmentClock? clock;
  final DateTime? now;

  /// The room the floating controls take at the bottom.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final heart = liveHeartNow(context, ref, sessionKey, live);
    final reading = heart.reading;
    final bpm = reading?.bpm;
    final at = now;
    final guided = at == null
        ? null
        : guidedNowOf(
            clock,
            at,
            bpm: bpm,
            zones: ref.watch(guideZonesProvider),
          );
    final hero = Column(
      children: [
        if (guided != null) ...[
          GuidedBand(
            segment: guided.segment,
            range: guided.range,
            left: guided.left,
            position: guided.position,
          ),
          const SizedBox(height: 20),
        ],
        HeartLabel(color: heart.color, text: l10n.cardioLiveHeartRate),
        HeartFigure(bpm: bpm),
        Text(
          reading == null
              ? l10n.cardioLiveNoHeart
              : l10n.cardioLiveSource(reading.source),
          textAlign: TextAlign.center,
          style: AppText.secondary.copyWith(color: c.mu),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 8, 24, bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 8 - bottomInset).clamp(
              0,
              double.infinity,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 8),
              Column(
                children: [
                  hero,
                  const SizedBox(height: 36),
                  ZoneRow(
                    zones: heart.zones,
                    bpm: bpm,
                    label: l10n.watchLiveZone,
                    height: 68,
                  ),
                  const SizedBox(height: 32),
                  liveHeartStats(context, heart),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 8),
                child: heart.assumed
                    ? LiveNote(text: l10n.cardioLiveZonesAssumed)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
