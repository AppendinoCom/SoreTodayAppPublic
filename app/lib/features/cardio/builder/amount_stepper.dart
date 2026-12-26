import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

/// A large − and + around a value, for changing a time, a distance or a
/// count in steps without typing. Holding a button repeats its step.
class AmountStepper extends StatelessWidget {
  const AmountStepper({
    required this.value,
    required this.onLess,
    required this.onMore,
    required this.lessLabel,
    required this.moreLabel,
    this.keyPrefix = 'stepper',
    this.onValueTap,
    super.key,
  });

  /// Opens a list of values to jump to; `null` leaves the value plain.
  final VoidCallback? onValueTap;

  /// The value as shown: `0:30`, `5 km`, `7`.
  final String value;

  /// One step down or up; `null` at the end of the range.
  final VoidCallback? onLess;
  final VoidCallback? onMore;
  final String lessLabel;
  final String moreLabel;

  /// Prefixes the buttons' and value's keys: `<prefix>_less`.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        _RepeatButton(
          key: Key('${keyPrefix}_less'),
          icon: Icons.remove_rounded,
          tooltip: lessLabel,
          onStep: onLess,
        ),
        Expanded(
          child: InkWell(
            key: Key('${keyPrefix}_value'),
            borderRadius: BorderRadius.circular(AppRadii.field),
            onTap: onValueTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: AppText.big.copyWith(
                  color: c.tx,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
        _RepeatButton(
          key: Key('${keyPrefix}_more'),
          icon: Icons.add_rounded,
          tooltip: moreLabel,
          onStep: onMore,
        ),
      ],
    );
  }
}

/// A round button that steps once on a tap and keeps stepping while held.
class _RepeatButton extends StatefulWidget {
  const _RepeatButton({
    required this.icon,
    required this.tooltip,
    required this.onStep,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onStep;

  @override
  State<_RepeatButton> createState() => _RepeatButtonState();
}

class _RepeatButtonState extends State<_RepeatButton> {
  Timer? _repeat;

  void _start() {
    _repeat?.cancel();
    _repeat = Timer.periodic(const Duration(milliseconds: 120), (_) {
      final step = widget.onStep;
      if (step == null) return _stop();
      step();
    });
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPressStart: widget.onStep == null ? null : (_) => _start(),
    onLongPressEnd: (_) => _stop(),
    onLongPressCancel: _stop,
    child: IconButton.filledTonal(
      tooltip: widget.tooltip,
      iconSize: 28,
      constraints: const BoxConstraints.tightFor(width: 56, height: 56),
      onPressed: widget.onStep,
      icon: Icon(widget.icon),
    ),
  );
}
