import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/cardio/live_phase.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../../common/cardio_text.dart';
import '../../common/sentence_case.dart';

/// The live view's session page: the time still to go, the whole session
/// as one bar of its phases in their colours with the position marked,
/// and the phases as a list, the one on standing out.
class CardioLiveTimeline extends ConsumerWidget {
  const CardioLiveTimeline({
    required this.phase,
    required this.segments,
    required this.bottomInset,
    super.key,
  });

  final LivePhase phase;
  final List<CardioSegment> segments;

  /// The room the floating controls take at the bottom.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = ref.watch(distanceUnitProvider);
    return ListView(
      key: const Key('live_timeline_page'),
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset),
      children: [
        Text(
          l10n.cardioPhaseTimeline.upperIn(context),
          textAlign: TextAlign.center,
          style: AppText.eyebrow.copyWith(color: c.mu, fontSize: 13),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.cardioPhaseToGo(liveClock(phase.toGo)),
            key: const Key('live_timeline_to_go'),
            style: AppText.big.copyWith(
              fontSize: 44,
              fontWeight: FontWeight.w700,
              color: c.tx,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 20),
        TimelineBar(phase: phase),
        const SizedBox(height: 24),
        for (final (i, segment) in segments.indexed)
          _PhaseRow(
            label: segmentLabel(l10n, segment.kind, isRunWalk: phase.isRunWalk),
            amount: segmentAmount(l10n, segment, unit),
            color: segmentColor(c, segment.kind),
            state: phase.timeline[i].state,
            now: l10n.cardioPhaseNow,
          ),
      ],
    );
  }
}

/// The session as one bar: each phase a block as wide as its share, done
/// ones faded, the one on taller, and a marker where the session is.
class TimelineBar extends StatelessWidget {
  const TimelineBar({required this.phase, this.height = 56, super.key});

  final LivePhase phase;

  /// The bar's height with its marker; the blocks scale with it.
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      key: const Key('live_timeline_bar'),
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              top: height / 7,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (final p in phase.timeline)
                    Expanded(
                      flex: (p.share * 1000).round().clamp(1, 1000),
                      child: Container(
                        height: p.state == PhaseState.current
                            ? height * 11 / 14
                            : height / 2,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: segmentColor(c, p.kind).withValues(
                            alpha: p.state == PhaseState.done ? 0.3 : 1,
                          ),
                          borderRadius: BorderRadius.circular(height / 9),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              left: (constraints.maxWidth * phase.position - 2).clamp(
                0,
                constraints.maxWidth - 4,
              ),
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: c.tx,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One phase of the list: its colour, name and length; done ones ticked
/// and quiet, the one on marked Now.
class _PhaseRow extends StatelessWidget {
  const _PhaseRow({
    required this.label,
    required this.amount,
    required this.color,
    required this.state,
    required this.now,
  });

  final String label;
  final String amount;
  final Color color;
  final PhaseState state;
  final String now;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final isNow = state == PhaseState.current;
    final isDone = state == PhaseState.done;
    final text = isDone ? c.li : c.tx;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isNow ? color.withValues(alpha: 0.15) : null,
        borderRadius: BorderRadius.circular(16),
        border: isNow ? Border.all(color: color, width: 2) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDone ? 0.3 : 1),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppText.cardTitle.copyWith(
                color: text,
                fontWeight: isNow ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
          if (isNow)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text(
                now.upperIn(context),
                style: AppText.eyebrow.copyWith(color: color, fontSize: 12),
              ),
            ),
          Text(
            amount,
            style: AppText.cardTitle.copyWith(
              color: text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (isDone) ...[
            const SizedBox(width: 8),
            Icon(Icons.check_rounded, size: 18, color: c.li),
          ],
        ],
      ),
    );
  }
}
