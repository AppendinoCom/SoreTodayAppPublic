import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../../common/cardio_text.dart';
import '../../common/sentence_case.dart';

/// A change of phase over the whole of the live view's pages: the new
/// phase's colour edge to edge, `NOW` and its name very large, and how
/// long it is. It sweeps in, holds and fades by itself after [shown]; a
/// tap lets it go at once. Over every page, so it is seen whichever is
/// open.
class PhaseBanner extends ConsumerStatefulWidget {
  const PhaseBanner({required this.segment, this.isRunWalk = false, super.key});

  final CardioSegment segment;

  /// Whether the session calls its parts run and walk.
  final bool isRunWalk;

  /// How long the banner stays.
  static const shown = Duration(milliseconds: 2600);

  @override
  ConsumerState<PhaseBanner> createState() => _PhaseBannerState();
}

class _PhaseBannerState extends ConsumerState<PhaseBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: PhaseBanner.shown,
  )..forward();
  bool _dismissed = false;

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  /// In fast, hold, out gently: the opacity over the banner's life.
  double _opacity(double t) {
    if (t < 0.08) return t / 0.08;
    if (t > 0.85) return ((1 - t) / 0.15).clamp(0, 1);
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(distanceUnitProvider);
    final color = segmentColor(context.c, widget.segment.kind);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      onTap: () => setState(() => _dismissed = true),
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, child) {
          final t = reduce ? 0.5 : _motion.value;
          final grow = t < 0.12 ? 0.85 + 0.15 * (t / 0.12) : 1.0;
          return Opacity(
            opacity: _opacity(t),
            child: Transform.scale(scale: grow, child: child),
          );
        },
        child: Container(
          key: const Key('phase_banner'),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(32),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(24),
          child: Semantics(
            liveRegion: true,
            label: l10n.cardioPhaseStarted(
              segmentLabel(
                l10n,
                widget.segment.kind,
                isRunWalk: widget.isRunWalk,
              ),
            ),
            excludeSemantics: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.cardioPhaseNow.upperIn(context),
                  style: AppText.eyebrow.copyWith(
                    fontSize: 18,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    segmentLabel(
                      l10n,
                      widget.segment.kind,
                      isRunWalk: widget.isRunWalk,
                    ).upperIn(context),
                    maxLines: 1,
                    style: AppText.big.copyWith(
                      fontSize: 64,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  segmentAmount(l10n, widget.segment, unit),
                  style: AppText.big.copyWith(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
