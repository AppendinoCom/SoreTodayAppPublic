import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/rest/rest_rules.dart';
import '../../../domain/rest/rest_timer.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../common/sentence_case.dart';
import '../workout_text.dart';
import 'rest_timer_controller.dart';

/// The running rest as a card along the bottom of the screen, in its
/// middle also where a camera or the clock takes one side. Takes no room
/// while no rest runs or while it shows as the small circle.
class RestTimerBar extends StatelessWidget {
  const RestTimerBar({super.key});

  @override
  Widget build(BuildContext context) => _RestWatch(
    builder: (context, rest, display, now) => display == RestDisplay.card
        ? _RestCard(timer: rest.timer, now: now)
        : const SizedBox.shrink(),
  );
}

/// The running rest as a small circle, for the app bar. A tap makes it the
/// card again.
class RestTimerMini extends StatelessWidget {
  const RestTimerMini({super.key});

  @override
  Widget build(BuildContext context) => _RestWatch(
    builder: (context, rest, display, now) => display == RestDisplay.mini
        ? _RestCircle(timer: rest.timer, now: now)
        : const SizedBox.shrink(),
  );
}

typedef _RestBuilder = Widget Function(
  BuildContext context,
  ActiveRest rest,
  RestDisplay display,
  DateTime now,
);

/// Follows the running rest and rebuilds when what it shows changes: the
/// seconds left, or the form the timer takes. It draws nothing that moves
/// on its own, so a screen with a timer on it still comes to rest.
class _RestWatch extends ConsumerStatefulWidget {
  const _RestWatch({required this.builder});

  final _RestBuilder builder;

  @override
  ConsumerState<_RestWatch> createState() => _RestWatchState();
}

class _RestWatchState extends ConsumerState<_RestWatch> {
  static const _tick = Duration(milliseconds: 250);

  Timer? _ticker;
  bool _isCovered = false;
  (int, RestDisplay)? _shown;

  DateTime get _now => ref.read(clockProvider)();

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  (int, RestDisplay)? _state(ActiveRest? rest) {
    if (rest == null) return null;
    final now = _now;
    final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
    final display = restDisplay(
      prefs.timerStyle,
      shownFor: now.difference(rest.timer.startedAt),
      isCovered: _isCovered,
      choice: rest.choice,
    );
    return (rest.timer.secondsLeft(now), display);
  }

  void _check() {
    if (!mounted) return;
    if (_state(ref.read(restTimerProvider)) != _shown) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rest = ref.watch(restTimerProvider);
    ref.watch(prefsProvider);
    // A sheet over the screen or the keyboard covers the card.
    _isCovered =
        MediaQuery.viewInsetsOf(context).bottom > 0 ||
        !(ModalRoute.of(context)?.isCurrent ?? true);
    if (rest == null) {
      _ticker?.cancel();
      _ticker = null;
      _shown = null;
      return const SizedBox.shrink();
    }
    _ticker ??= Timer.periodic(_tick, (_) => _check());
    final shown = _shown = _state(rest)!;
    return widget.builder(context, rest, shown.$2, _now);
  }
}

String _restTitle(AppLocalizations l10n, RestTimer timer) {
  final kind = switch (timer.kind) {
    RestKind.warmup => l10n.restKindWarmup,
    RestKind.superset => l10n.restKindSuperset,
    RestKind.set || RestKind.manual => l10n.restKindSet,
  };
  final name = timer.exerciseName;
  return name == null ? kind : '$kind · $name';
}

class _RestCard extends ConsumerWidget {
  const _RestCard({required this.timer, required this.now});

  final RestTimer timer;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final controller = ref.read(restTimerProvider.notifier);
    return SafeArea(
      top: false,
      left: false,
      right: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: CentredBar(
        child: Container(
          key: const ValueKey('rest_card'),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.inverse,
            borderRadius: BorderRadius.circular(AppRadii.card),
            boxShadow: context.shadows.card,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _restTitle(l10n, timer).upperIn(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.eyebrow.copyWith(
                              color: c.onInverse.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.restMinimise,
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: c.onInverse.withValues(alpha: 0.65),
                          ),
                          onPressed: () => controller.show(RestDisplay.mini),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatClock(
                              Duration(seconds: timer.secondsLeft(now)),
                            ),
                            style: AppText.big.copyWith(
                              color: c.onInverse,
                              fontFamily: AppFonts.mono,
                            ),
                          ),
                        ),
                        _RestButton(
                          label: l10n.restShorter,
                          onTap: () => controller.shift(-15),
                        ),
                        const SizedBox(width: 6),
                        _RestButton(
                          label: l10n.restLonger,
                          onTap: () => controller.shift(15),
                        ),
                        const SizedBox(width: 6),
                        _RestButton(
                          label: l10n.restSkip,
                          isMain: true,
                          onTap: controller.skip,
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ],
                ),
              ),
              LinearProgressIndicator(
                value: 1 - timer.progress(now),
                minHeight: 4,
                color: c.ac,
                backgroundColor: c.onInverse.withValues(alpha: 0.14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestButton extends StatelessWidget {
  const _RestButton({
    required this.label,
    required this.onTap,
    this.isMain = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isMain;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: isMain ? c.ac : c.onInverse.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(AppRadii.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 38,
          constraints: const BoxConstraints(minWidth: 54),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppText.secondary.copyWith(
              color: isMain ? c.onAccent : c.onInverse,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _RestCircle extends ConsumerWidget {
  const _RestCircle({required this.timer, required this.now});

  final RestTimer timer;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final seconds = timer.secondsLeft(now);
    return Tooltip(
      message: l10n.restExpand,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            ref.read(restTimerProvider.notifier).show(RestDisplay.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: SizedBox.square(
            dimension: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CircularProgressIndicator(
                    value: 1 - timer.progress(now),
                    strokeWidth: 3,
                    color: c.ac,
                    backgroundColor: c.seg,
                  ),
                ),
                Text(
                  seconds < 100
                      ? '$seconds'
                      : formatClock(Duration(seconds: seconds)),
                  style: AppText.counter.copyWith(
                    color: c.tx,
                    fontSize: seconds < 100 ? 13 : 10,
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
