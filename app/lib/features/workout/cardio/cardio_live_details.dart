import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/segment_clock.dart';
import '../../../domain/watch/watch_live.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../../common/cardio_text.dart';

/// The live view's second page, in the same hand as the first: the
/// distance as the hero (the watch's indoor estimate marked), then a
/// grouped card with the segment on and what is left of it, the target,
/// the pace and the heart-rate source, and Next segment for a session of
/// several.
class CardioLiveDetails extends ConsumerWidget {
  const CardioLiveDetails({
    required this.live,
    required this.clock,
    required this.now,
    required this.controls,
    this.showSegment = true,
    this.bottomInset = 0,
    super.key,
  });

  final WatchLive? live;
  final SegmentClock? clock;
  final DateTime now;
  final SessionControls? controls;

  /// Whether the segment shows here: not when the phase page tells it.
  final bool showSegment;

  /// The room the floating controls take at the bottom.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(distanceUnitProvider);
    final locale = Localizations.localeOf(context).toString();
    final live = this.live;
    final clock = this.clock;
    final current = clock?.current;
    final left = clock == null || !clock.isStarted ? null : clock.left(now);
    final meters = live?.meters;
    final pace = live?.pace;
    final distance = meters == null
        ? '--'
        : formatDistance(meters, unit, locale);
    final rows = <(String, String)>[
      if (showSegment && clock != null && current != null)
        (
          l10n.cardioLiveSegment,
          [
            segmentLabel(l10n, current.kind),
            l10n.watchLiveOf(clock.index + 1, clock.segments.length),
            if (left != null) l10n.watchLiveLeft(liveClock(left)),
          ].join(' · '),
        ),
      if (live?.targetZone case final zone?)
        (l10n.cardioLiveTarget, l10n.watchLiveZone(zone)),
      (l10n.cardioLivePace, pace == null ? '--' : formatPace(l10n, pace, unit)),
      if (live?.source case final source?) (l10n.cardioLiveHeartRate, source),
    ];
    final controls = this.controls;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: const Key('live_details'),
        padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 8 - bottomInset).clamp(
              0,
              double.infinity,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DistanceHero(
                label: l10n.cardioLiveDistance,
                value: distance,
                note: meters != null && live!.isEstimate
                    ? l10n.watchLiveEstimate
                    : null,
              ),
              const SizedBox(height: 28),
              _Group(rows: rows),
              if (controls != null &&
                  clock != null &&
                  clock.isRunning &&
                  clock.segments.length > 1) ...[
                const SizedBox(height: 20),
                FilledButton.tonalIcon(
                  key: const Key('live_next'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: controls.next,
                  icon: const Icon(Icons.skip_next_rounded),
                  label: Text(l10n.watchLiveNext),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The distance, centred and large, its label above it.
class _DistanceHero extends StatelessWidget {
  const _DistanceHero({required this.label, required this.value, this.note});

  final String label;
  final String value;

  /// `(estimate)` beside the figure, when it is one.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.route_rounded, color: c.ac, size: 20),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: AppText.cardTitleSm.copyWith(color: c.mu),
              ),
            ),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            key: const Key('live_distance'),
            maxLines: 1,
            style: AppText.big.copyWith(
              fontSize: 72,
              height: 1.15,
              letterSpacing: -2,
              color: value == '--' ? c.li : c.tx,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (note case final note?)
          Text(note, style: AppText.secondary.copyWith(color: c.mu)),
      ],
    );
  }
}

/// Label and value rows in one rounded card, hairlines between them.
class _Group extends StatelessWidget {
  const _Group({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.cardGlass,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.bd),
      ),
      child: Column(
        children: [
          for (final (i, (label, value)) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 18, color: c.bds),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              child: Row(
                children: [
                  Text(label, style: AppText.bodyLg.copyWith(color: c.mu)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: AppText.cardTitle.copyWith(
                        color: c.tx,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
