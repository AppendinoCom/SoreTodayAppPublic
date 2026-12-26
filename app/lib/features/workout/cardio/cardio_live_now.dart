import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/live_phase.dart';
import '../../../domain/cardio/segment_clock.dart';
import '../../../domain/cardio/target_range.dart';
import '../../../domain/watch/watch_live.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import 'cardio_live_phase.dart';
import 'cardio_live_timeline.dart';
import 'guided_cues.dart';
import 'live_heart_parts.dart';

/// The live view's first page for a session of several phases: the phase
/// and the heart together, so neither hides the other. On top the phase
/// card ([PhaseCard]), what comes next with Next, and the session as a
/// thin bar; under them the heart rate large, the range to stay in and
/// whether it is in it (a guided segment) or where the reading comes
/// from, the zones with the range bracketed, and time in the zone and the
/// average. Fills the screen and scrolls only when the text is large.
class CardioLiveNow extends ConsumerWidget {
  const CardioLiveNow({
    required this.sessionKey,
    required this.phase,
    required this.clock,
    required this.now,
    required this.live,
    required this.bottomInset,
    this.showCountdown = true,
    this.onNext,
    super.key,
  });

  final String sessionKey;
  final LivePhase phase;
  final SegmentClock? clock;
  final DateTime now;
  final WatchLive? live;

  /// Whether the phase card counts down its last 3 seconds.
  final bool showCountdown;

  /// Moves on to the next phase; `null` while the session does not run.
  final VoidCallback? onNext;

  /// The room the floating controls take at the bottom.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final heart = liveHeartNow(context, ref, sessionKey, live);
    final bpm = heart.reading?.bpm;
    final guided = guidedNowOf(
      clock,
      now,
      bpm: bpm,
      zones: ref.watch(guideZonesProvider),
    );
    final top = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PhaseCard(phase: phase, showCountdown: showCountdown),
        const SizedBox(height: 12),
        PhaseNextRow(phase: phase, onNext: onNext),
        const SizedBox(height: 12),
        TimelineBar(phase: phase, height: 22),
        const SizedBox(height: 20),
        HeartFigure(bpm: bpm, size: 88, heartColor: heart.color),
        const SizedBox(height: 2),
        _HeartLine(heart: heart, guided: guided),
        const SizedBox(height: 18),
        ZoneRow(
          zones: heart.zones,
          bpm: bpm,
          label: l10n.watchLiveZone,
          height: 48,
          target: guided?.range.span,
        ),
        const SizedBox(height: 16),
        liveHeartStats(context, heart),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: const Key('live_now_page'),
        padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 8 - bottomInset).clamp(
              0,
              double.infinity,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              top,
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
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

/// Under the heart rate: in a guided segment the range to stay in and
/// whether the heart rate is in it (green) or out (amber); otherwise
/// where the reading comes from, or that none came yet.
class _HeartLine extends StatelessWidget {
  const _HeartLine({required this.heart, required this.guided});

  final LiveHeartNow heart;
  final GuidedNow? guided;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final quiet = AppText.secondary.copyWith(color: c.mu);
    final guided = this.guided;
    final reading = heart.reading;
    if (guided == null) {
      return Text(
        reading == null
            ? l10n.cardioLiveNoHeart
            : l10n.cardioLiveSource(reading.source),
        textAlign: TextAlign.center,
        style: quiet,
      );
    }
    final range = guided.range;
    final (status, color) = switch (guided.position) {
      RangePosition.inside => (l10n.cardioTargetIn, c.gr),
      RangePosition.below => (l10n.cardioTargetBelow, c.am),
      RangePosition.above => (l10n.cardioTargetAbove, c.am),
      null when range is BpmRange => (l10n.cardioTargetNoHeart, c.mu),
      null => (null, c.mu),
    };
    return Text.rich(
      key: const Key('live_target_line'),
      textAlign: TextAlign.center,
      TextSpan(
        style: quiet,
        children: [
          TextSpan(
            text: switch (range) {
              BpmRange(low: _?, high: _?) =>
                '${l10n.cardioTargetLabel} ${rangeText(l10n, range)}',
              _ => rangeText(l10n, range),
            },
          ),
          if (status != null)
            TextSpan(
              text: ' · $status',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
        ],
      ),
    );
  }
}
