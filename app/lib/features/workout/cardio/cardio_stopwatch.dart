import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../l10n/generated/app_localizations.dart';

/// When the stopwatch of each set row was started, by the row's key. Kept
/// outside the rows, so a stopwatch runs on while its card is closed or
/// the list scrolls it away.
final cardioStopwatchProvider =
    NotifierProvider<CardioStopwatches, Map<String, DateTime>>(
      CardioStopwatches.new,
    );

class CardioStopwatches extends Notifier<Map<String, DateTime>> {
  @override
  Map<String, DateTime> build() => const {};

  void start(String key, DateTime at) => state = {...state, key: at};

  /// Stops the stopwatch of [key]; the whole seconds it ran, or `null`
  /// when it was not running.
  int? stop(String key, DateTime at) {
    final started = state[key];
    if (started == null) return null;
    state = {...state}..remove(key);
    return at.difference(started).inSeconds;
  }
}

/// The play and stop button of a set row's stopwatch. While it runs,
/// [onTick] gets the seconds so far once a second; [onStop] gets the time
/// it ran.
class StopwatchButton extends ConsumerStatefulWidget {
  const StopwatchButton({
    required this.rowKey,
    required this.onTick,
    required this.onStop,
    super.key,
  });

  final String rowKey;
  final ValueChanged<int> onTick;
  final ValueChanged<int> onStop;

  @override
  ConsumerState<StopwatchButton> createState() => _StopwatchButtonState();
}

class _StopwatchButtonState extends ConsumerState<StopwatchButton> {
  Timer? _ticker;

  DateTime get _now => ref.read(clockProvider)();

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _follow(DateTime? started) {
    if (started == null) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      widget.onTick(_now.difference(started).inSeconds);
    });
  }

  void _toggle(DateTime? started) {
    final stopwatches = ref.read(cardioStopwatchProvider.notifier);
    if (started == null) {
      stopwatches.start(widget.rowKey, _now);
      widget.onTick(0);
      return;
    }
    final seconds = stopwatches.stop(widget.rowKey, _now);
    if (seconds != null) widget.onStop(seconds);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final started = ref.watch(
      cardioStopwatchProvider.select((all) => all[widget.rowKey]),
    );
    _follow(started);
    final isRunning = started != null;
    return IconButton(
      key: const ValueKey('stopwatch'),
      tooltip: isRunning ? l10n.stopwatchStop : l10n.stopwatchStart,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: isRunning ? c.ac : c.seg,
        foregroundColor: isRunning ? c.card : c.mu,
      ),
      onPressed: () => _toggle(started),
      icon: Icon(
        isRunning ? Icons.stop_rounded : Icons.timer_outlined,
        size: 20,
      ),
    );
  }
}
