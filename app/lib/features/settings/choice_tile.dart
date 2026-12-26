import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../common/shrink_text.dart';
import 'settings_widgets.dart';

/// A setting with a handful of values, picked right in the row, and a line
/// saying what the picked one does.
class ChoiceTile<T> extends StatelessWidget {
  const ChoiceTile({
    required this.icon,
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.color,
    this.tint,
    this.hint,
    super.key,
  });

  final IconData icon;
  final Color? color;
  final Color? tint;
  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(icon, color: color, tint: tint),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedPicker<T>(
            values: values,
            selected: selected,
            labelOf: labelOf,
            onChanged: onChanged,
          ),
          if (hint != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(hint!, style: AppText.caption.copyWith(color: c.mu)),
            ),
          ],
        ],
      ),
    );
  }
}

/// A grey track with the picked segment raised on it.
class SegmentedPicker<T> extends StatelessWidget {
  const SegmentedPicker({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    super.key,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: context.c.seg,
      borderRadius: BorderRadius.circular(AppRadii.field),
    ),
    child: Row(
      children: [
        for (final (index, value) in values.indexed) ...[
          if (index > 0) const SizedBox(width: 2),
          Expanded(child: _segment(context, value)),
        ],
      ],
    ),
  );

  Widget _segment(BuildContext context, T value) {
    final c = context.c;
    final isPicked = value == selected;
    return Semantics(
      button: true,
      selected: isPicked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (isPicked) return;
          HapticFeedback.selectionClick();
          onChanged(value);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 36,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isPicked ? c.sega : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadii.field - 3),
            boxShadow: isPicked ? context.shadows.card : null,
          ),
          child: ShrinkText(
            labelOf(value),
            alignment: Alignment.center,
            style: AppText.secondary.copyWith(
              fontWeight: isPicked ? FontWeight.w600 : FontWeight.w500,
              color: isPicked ? c.tx : c.mu,
            ),
          ),
        ),
      ),
    );
  }
}
