import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/live_phase.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../../common/cardio_text.dart';
import '../../common/sentence_case.dart';

/// The phase on as a card in its colour, small enough to leave the heart
/// rate in view under it: `PHASE 2 OF 6` and the name on the left, the
/// time left large on the right, and a bar of the phase gone by. In the
/// last 3 seconds the card takes the next phase's colour and counts down
/// to it, still the same size. In its top corner Restart phase, while the
/// session runs or is paused.
class PhaseCard extends StatelessWidget {
  const PhaseCard({
    required this.phase,
    this.showCountdown = true,
    this.onRestart,
    super.key,
  });

  final LivePhase phase;

  /// Starts the phase over; `null` leaves the button out.
  final VoidCallback? onRestart;

  /// Whether the last 3 seconds count down (phase cues on).
  final bool showCountdown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final countdown = showCountdown ? phase.countdown : null;
    final next = phase.next;
    final isCounting = countdown != null && next != null;
    final color = segmentColor(c, isCounting ? next.kind : phase.current.kind);
    final eyebrow = Text(
      switch (phase.round) {
        (:final round, :final rounds) => l10n.cardioRoundOf(round, rounds),
        null => l10n.cardioPhaseOf(phase.index + 1, phase.count),
      }.upperIn(context),
      key: const Key('live_phase_eyebrow'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.eyebrow.copyWith(
        fontSize: 12,
        color: Colors.white.withValues(alpha: 0.85),
      ),
    );
    return AnimatedContainer(
      key: const Key('live_phase_block'),
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: isCounting
          ? _CountingDown(
              eyebrow: eyebrow,
              seconds: countdown,
              label: l10n.cardioPhaseStartsIn(
                segmentLabel(l10n, next.kind, isRunWalk: phase.isRunWalk),
              ),
            )
          : _OnNow(phase: phase, eyebrow: eyebrow, onRestart: onRestart),
    );
  }
}

/// The phase's name beside the time left in it, and the bar under them.
class _OnNow extends StatelessWidget {
  const _OnNow({
    required this.phase,
    required this.eyebrow,
    required this.onRestart,
  });

  final LivePhase phase;
  final Widget eyebrow;
  final VoidCallback? onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final left = phase.left;
    final progress = phase.progress;
    final onRestart = this.onRestart;
    final name = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        eyebrow,
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            segmentLabel(
              l10n,
              phase.current.kind,
              isRunWalk: phase.isRunWalk,
            ).upperIn(context),
            key: const Key('live_phase_name'),
            maxLines: 1,
            style: AppText.big.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          // As tall as the ring, so Restart keeps to the top corner.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: progress == null ? 0 : _Ring._size,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: onRestart == null
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (onRestart != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _RestartButton(onPressed: onRestart),
                  ),
                name,
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        if (progress != null)
          _Ring(
            left: progress,
            child: _Left(left: left, inRing: true),
          )
        else
          Flexible(child: _Left(left: left)),
      ],
    );
  }
}

/// Restart phase, light on the card's colour: quieter than the time left,
/// large enough to hit on a treadmill.
class _RestartButton extends StatelessWidget {
  const _RestartButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    key: const Key('live_restart_phase'),
    style: TextButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: Colors.white.withValues(alpha: 0.18),
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shape: const StadiumBorder(),
    ),
    onPressed: onPressed,
    icon: const Icon(Icons.replay_rounded, size: 20),
    label: Text(
      AppLocalizations.of(context).cardioPhaseRestart,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

/// A ring round the time left that empties as the phase runs out.
class _Ring extends StatelessWidget {
  const _Ring({required this.left, required this.child});

  /// How far through the phase, 0–1.
  final double left;
  final Widget child;

  static const _size = 132.0;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    key: const Key('live_phase_ring'),
    dimension: _size,
    child: Stack(
      fit: StackFit.expand,
      children: [
        CircularProgressIndicator(
          value: 1 - left,
          strokeWidth: 8,
          strokeCap: StrokeCap.round,
          color: Colors.white,
          backgroundColor: Colors.white.withValues(alpha: 0.3),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Center(child: child),
        ),
      ],
    ),
  );
}

/// The time left, large, `LEFT` under it; for a phase ended by hand, to
/// tap Next.
class _Left extends StatelessWidget {
  const _Left({required this.left, this.inRing = false});

  final int? left;

  /// Centred in the ring rather than set to the right.
  final bool inRing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final seconds = left;
    final quiet = Colors.white.withValues(alpha: 0.85);
    if (seconds == null) {
      return Text(
        l10n.cardioPhaseByHand,
        textAlign: TextAlign.right,
        style: AppText.secondary.copyWith(color: quiet),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: inRing
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.end,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            liveClock(seconds),
            key: const Key('live_phase_left'),
            maxLines: 1,
            style: AppText.big.copyWith(
              fontSize: 52,
              height: 1,
              letterSpacing: -1.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Text(
          l10n.cardioPhaseLeft.upperIn(context),
          style: AppText.eyebrow.copyWith(fontSize: 12, color: quiet),
        ),
      ],
    );
  }
}

/// `HARD IN` beside a large 3, 2, 1 that pops in each second.
class _CountingDown extends StatelessWidget {
  const _CountingDown({
    required this.eyebrow,
    required this.seconds,
    required this.label,
  });

  final Widget eyebrow;
  final int seconds;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            eyebrow,
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label.upperIn(context),
                maxLines: 1,
                style: AppText.big.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      TweenAnimationBuilder<double>(
        key: ValueKey('countdown_$seconds'),
        tween: Tween(begin: 1.4, end: 1),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Text(
          '$seconds',
          key: const Key('live_phase_countdown'),
          style: AppText.big.copyWith(
            fontSize: 64,
            height: 1,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    ],
  );
}

/// What comes after the phase on, with a dot in its colour, and Next for
/// a phase that does not end by itself (or to move on early).
class PhaseNextRow extends ConsumerWidget {
  const PhaseNextRow({required this.phase, this.onNext, super.key});

  final LivePhase phase;

  /// Moves on to the next phase; `null` while the session does not run.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = ref.watch(distanceUnitProvider);
    final next = phase.next;
    final text = next == null
        ? l10n.cardioPhaseLast
        : '${l10n.cardioPhaseThen(segmentLabel(l10n, next.kind, isRunWalk: phase.isRunWalk))}'
              ' · ${segmentAmount(l10n, next, unit)}';
    final color = next == null ? c.li : segmentColor(c, next.kind);
    final onNext = this.onNext;
    final line = Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            key: const Key('live_phase_next'),
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
        ),
      ],
    );
    if (onNext == null) return line;
    final button = FilledButton.tonalIcon(
      key: const Key('live_next'),
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: const StadiumBorder(),
      ),
      onPressed: onNext,
      icon: const Icon(Icons.skip_next_rounded, size: 20),
      label: Text(l10n.watchLiveNext),
    );
    // Large text leaves no room beside the line: Next goes under it.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [line, const SizedBox(height: 8), button],
      );
    }
    return Row(
      children: [
        Expanded(child: line),
        const SizedBox(width: 8),
        button,
      ],
    );
  }
}
