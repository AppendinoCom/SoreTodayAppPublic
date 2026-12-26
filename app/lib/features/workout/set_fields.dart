import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

/// Column widths shared by the set rows and their header.
abstract final class SetColumns {
  static const tag = 34.0;
  static const weight = 62.0;
  static const count = 48.0;
  static const rir = 40.0;
  static const check = 38.0;
  static const gap = 6.0;

  /// The load, the count and the effort beside each other.
  static const fields = weight + gap + count + gap + rir;

  /// Without an RIR column the load and the count share its room.
  static double weightFor({required bool hasRir}) =>
      hasRir ? weight : weight + 24;
  static double countFor({required bool hasRir}) =>
      hasRir ? count : count + rir + gap - 24;
}

/// What a set field takes. A [clock] is a time such as `25:30`.
enum SetFieldKind { decimal, whole, text, clock }

/// One input of a set row. It selects its content on focus, so typing
/// replaces what is there.
class SetField extends StatefulWidget {
  const SetField({
    required this.controller,
    required this.width,
    required this.hint,
    required this.onChanged,
    this.onLeft,
    this.kind = SetFieldKind.whole,
    this.isEnabled = true,
    this.isDone = false,
    this.semanticLabel,
    super.key,
  });

  final TextEditingController controller;
  final double width;
  final String hint;
  final ValueChanged<String> onChanged;

  /// The field lost focus: typing is over.
  final VoidCallback? onLeft;
  final SetFieldKind kind;
  final bool isEnabled;

  /// The set is logged: the field sits on the row's own tint.
  final bool isDone;
  final String? semanticLabel;

  @override
  State<SetField> createState() => _SetFieldState();
}

class _SetFieldState extends State<SetField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) return widget.onLeft?.call();
      widget.controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: widget.controller.text.length,
      );
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final isText = widget.kind == SetFieldKind.text;
    final isClock = widget.kind == SetFieldKind.clock;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
      borderSide: BorderSide.none,
    );
    return SizedBox(
      width: widget.width,
      child: Semantics(
        label: widget.semanticLabel,
        child: TextField(
          controller: widget.controller,
          focusNode: _focus,
          enabled: widget.isEnabled,
          onChanged: widget.onChanged,
          textAlign: TextAlign.center,
          keyboardType: isText
              ? TextInputType.text
              // The number pad has no colon; this keyboard has both.
              : isClock
              ? TextInputType.datetime
              : TextInputType.numberWithOptions(
                  decimal: widget.kind == SetFieldKind.decimal,
                ),
          inputFormatters: [
            if (!isText)
              FilteringTextInputFormatter.allow(
                RegExp(switch (widget.kind) {
                  SetFieldKind.decimal => r'[0-9.,]',
                  SetFieldKind.clock => r'[0-9:.,]',
                  _ => r'[0-9]',
                }),
              ),
            LengthLimitingTextInputFormatter(
              isText
                  ? 14
                  : isClock
                  ? 8
                  : 6,
            ),
          ],
          style: AppText.cardTitle.copyWith(
            color: c.tx,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: widget.isDone ? c.card.withValues(alpha: 0.6) : c.seg,
            hintText: widget.hint,
            hintStyle: AppText.cardTitle.copyWith(
              color: c.li,
              fontWeight: FontWeight.w400,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 10,
            ),
            border: border,
            enabledBorder: border,
            disabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: BorderSide(color: c.ac, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tick that logs a set, and takes it back.
class SetCheckButton extends StatelessWidget {
  const SetCheckButton({
    required this.isLogged,
    required this.tooltip,
    required this.onTap,
    this.dimension = SetColumns.check,
    super.key,
  });

  final bool isLogged;
  final String tooltip;
  final VoidCallback? onTap;

  /// The side of the square; smaller on a logged set's folded line.
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final colors = Theme.of(context).extension<SetColors>()!;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isLogged ? colors.done : c.seg,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.field),
          child: SizedBox.square(
            dimension: dimension,
            child: Icon(
              Icons.check_rounded,
              size: dimension < SetColumns.check ? 18 : 22,
              color: isLogged ? colors.onDone : c.mu,
            ),
          ),
        ),
      ),
    );
  }
}

/// The coloured label of a set: `W1`, `2`, `D1`, `LP`...
class SetTag extends StatelessWidget {
  const SetTag({
    required this.label,
    required this.color,
    this.height = 30,
    super.key,
  });

  final String label;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: SetColumns.tag,
    height: height,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(10),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        style: AppText.counter.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

/// Text that shrinks a little rather than wrap or cut off.
class OneLine extends StatelessWidget {
  const OneLine(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      maxLines: 1,
      style: style?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}

/// The ground of an open set row: tinted once the set is logged, and
/// outlined in the accent while it is the set the lifter is at.
class SetRowFrame extends StatelessWidget {
  const SetRowFrame({
    required this.child,
    this.isLogged = false,
    this.isCurrent = false,
    super.key,
  });

  final Widget child;
  final bool isLogged;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final colors = Theme.of(context).extension<SetColors>()!;
    return AnimatedContainer(
      key: isCurrent ? const ValueKey('current_set') : null,
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      decoration: BoxDecoration(
        color: isLogged
            ? colors.done.withValues(alpha: 0.12)
            : isCurrent
            ? c.ac.withValues(alpha: 0.07)
            : null,
        borderRadius: BorderRadius.circular(AppRadii.option),
        // Always a border, so the row keeps its size when it stops being
        // the current one.
        border: Border.all(
          color: isCurrent ? c.ac.withValues(alpha: 0.6) : Colors.transparent,
        ),
      ),
      child: child,
    );
  }
}
