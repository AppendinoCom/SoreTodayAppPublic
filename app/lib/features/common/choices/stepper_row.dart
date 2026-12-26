import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'choice_group.dart';
import 'value_row.dart';

/// A small count with a minus and a plus (`Lifting days a week  4  − +`).
/// It steps through [values] in order, so a value such as "Suggested"
/// can sit before the numbers. Put it in a `ChoiceGroup`.
class StepperRow<T> extends StatelessWidget {
  const StepperRow({
    required this.label,
    required this.values,
    required this.value,
    required this.onChanged,
    this.labelOf,
    this.hint,
    super.key,
  });

  final String label;
  final String? hint;
  final List<T> values;
  final T value;
  final ValueChanged<T> onChanged;

  /// How a value reads; its `toString` without one.
  final String Function(T value)? labelOf;

  String _text(T value) => labelOf?.call(value) ?? '$value';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final index = values.indexOf(value);
    final down = index > 0 ? () => _step(values[index - 1]) : null;
    final up = index >= 0 && index < values.length - 1
        ? () => _step(values[index + 1])
        : null;
    final shown = Text(
      _text(value),
      key: key == null ? null : ValueKey('${_keyName}_value'),
      maxLines: 1,
      style: AppText.section.copyWith(color: c.tx, fontSize: 20),
    );
    final buttons = ExcludeSemantics(
      child: _Buttons(keyName: _keyName, onMinus: down, onPlus: up),
    );
    final title = ChoiceRowTitle(title: label, hint: hint);
    return Semantics(
      label: label,
      value: _text(value),
      increasedValue: up == null ? null : _text(values[index + 1]),
      decreasedValue: down == null ? null : _text(values[index - 1]),
      onIncrease: up,
      onDecrease: down,
      hint: l10n.choiceStepperHint,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: isLargeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: title),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: ExcludeSemantics(child: shown)),
                      buttons,
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(child: ExcludeSemantics(child: title)),
                  const SizedBox(width: 12),
                  ExcludeSemantics(child: shown),
                  const SizedBox(width: 14),
                  buttons,
                ],
              ),
      ),
    );
  }

  String? get _keyName => switch (key) {
    ValueKey<String>(:final value) => value,
    _ => null,
  };

  void _step(T to) {
    HapticFeedback.selectionClick();
    onChanged(to);
  }
}

/// The minus and plus in one grey pill, parted by a hairline.
class _Buttons extends StatelessWidget {
  const _Buttons({required this.keyName, this.onMinus, this.onPlus});

  final String? keyName;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget button(String name, IconData icon, VoidCallback? onTap) => InkWell(
      key: keyName == null ? null : ValueKey('${keyName}_$name'),
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 36,
        child: Icon(icon, size: 20, color: onTap == null ? c.li : c.tx),
      ),
    );
    return Material(
      color: c.seg,
      borderRadius: BorderRadius.circular(AppRadii.field),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button('minus', Icons.remove_rounded, onMinus),
          SizedBox(height: 20, child: VerticalDivider(width: 1, color: c.bds)),
          button('plus', Icons.add_rounded, onPlus),
        ],
      ),
    );
  }
}
