import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../common/unit_text.dart';
import 'gym_weights_logic.dart';

/// How many of one weight the gym has, on its row: `− ×2 +`. Stepping
/// below one is not offered; a weight goes off the list by its tick.
class WeightCountPill extends StatelessWidget {
  const WeightCountPill({
    required this.keyName,
    required this.count,
    required this.weightLabel,
    required this.onChanged,
    super.key,
  });

  final String keyName;
  final int count;

  /// The weight it counts, for screen readers (`16 kg`).
  final String weightLabel;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    void step(int to) {
      HapticFeedback.selectionClick();
      onChanged(to);
    }

    final down = count > 1 ? () => step(count - 1) : null;
    final up = count < maxKettlebellCount ? () => step(count + 1) : null;
    Widget button(String name, IconData icon, VoidCallback? onTap) => InkWell(
      key: ValueKey('${keyName}_$name'),
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 32,
        child: Icon(icon, size: 18, color: onTap == null ? c.li : c.tx),
      ),
    );
    return Semantics(
      label: l10n.gymWeightCountOf(weightLabel),
      value: l10n.gymWeightTimes(count),
      increasedValue: up == null ? null : l10n.gymWeightTimes(count + 1),
      decreasedValue: down == null ? null : l10n.gymWeightTimes(count - 1),
      onIncrease: up,
      onDecrease: down,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Material(
            color: c.seg,
            borderRadius: BorderRadius.circular(AppRadii.field),
            clipBehavior: Clip.antiAlias,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                button('minus', Icons.remove_rounded, down),
                SizedBox(
                  width: 30,
                  child: Text(
                    l10n.gymWeightTimes(count),
                    key: ValueKey('${keyName}_value'),
                    textAlign: TextAlign.center,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                ),
                button('plus', Icons.add_rounded, up),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final _weightInput = FilteringTextInputFormatter.allow(
  RegExp(r'^\d{0,3}([.,]\d{0,2})?'),
);

/// A weight the usual choices do not have, typed in the lifter's unit.
class TypedWeightRow extends StatefulWidget {
  const TypedWeightRow({
    required this.unit,
    required this.onAdd,
    required this.keyName,
    super.key,
  });

  final WeightUnit unit;
  final String keyName;

  /// The weight typed, in kilograms.
  final ValueChanged<double> onAdd;

  @override
  State<TypedWeightRow> createState() => _TypedWeightRowState();
}

class _TypedWeightRowState extends State<TypedWeightRow> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final typed = parseNumber(_controller.text);
    if (typed == null || typed <= 0) return;
    widget.onAdd(widget.unit.toKg(typed));
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.choiceRangeAdd,
              style: AppText.bodyLg.copyWith(color: c.tx),
            ),
          ),
          SizedBox(
            width: 76,
            child: TextField(
              key: ValueKey('${widget.keyName}_field'),
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [_weightInput],
              textAlign: TextAlign.end,
              textInputAction: TextInputAction.done,
              style: AppText.cardTitle.copyWith(color: c.tx),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              onSubmitted: (_) => _add(),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            widget.unit.shownIn(l10n.localeName),
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
          IconButton(
            key: ValueKey('${widget.keyName}_add'),
            tooltip: l10n.choiceRangeAdd,
            onPressed: _add,
            icon: Icon(Icons.add_circle_rounded, color: c.acd),
          ),
        ],
      ),
    );
  }
}
