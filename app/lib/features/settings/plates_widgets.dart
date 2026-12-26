import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/unit_text.dart';
import 'settings_labels.dart';
import 'settings_widgets.dart';

/// Digits with one decimal comma or point, as a weight is typed.
final _weightInput = FilteringTextInputFormatter.allow(
  RegExp(r'^\d{0,4}([.,]\d{0,2})?'),
);

/// A small field for one weight, followed by its unit.
class WeightField extends StatelessWidget {
  const WeightField({
    required this.controller,
    required this.unit,
    this.onChanged,
    this.onSubmitted,
    this.hint,
    this.width = 84,
    super.key,
  });

  final TextEditingController controller;
  final WeightUnit unit;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final String? hint;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: width,
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [_weightInput],
            textAlign: TextAlign.end,
            textInputAction: TextInputAction.done,
            style: AppText.cardTitle.copyWith(color: c.tx),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: AppText.bodySm.copyWith(color: c.li),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
            ),
            // The whole value is replaced by what is typed next.
            onTap: () => controller.selection = TextSelection(
              baseOffset: 0,
              extentOffset: controller.text.length,
            ),
            onChanged: onChanged,
            onSubmitted: (_) => onSubmitted?.call(),
          ),
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 20),
          child: Text(
            unit.shownIn(AppLocalizations.of(context).localeName),
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        ),
      ],
    );
  }
}

/// One bar: what it is, and its weight to type over.
class BarWeightRow extends StatelessWidget {
  const BarWeightRow({
    required this.fieldKey,
    required this.icon,
    required this.title,
    required this.unit,
    required this.controller,
    required this.onChanged,
    this.color,
    this.tint,
    this.subtitle,
    super.key,
  });

  final Key fieldKey;
  final IconData icon;
  final Color? color;
  final Color? tint;
  final String title;
  final String? subtitle;
  final WeightUnit unit;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          IconBadge(icon, color: color, tint: tint),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.cardTitleSm.copyWith(color: c.tx)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppText.caption.copyWith(color: c.mu)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          WeightField(
            key: fieldKey,
            controller: controller,
            unit: unit,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// The plates as pills to tap away, and a field to add another.
class PlatesEditor extends StatelessWidget {
  const PlatesEditor({
    required this.unit,
    required this.plates,
    required this.newPlate,
    required this.onAdd,
    required this.onRemove,
    this.problem,
    super.key,
  });

  final WeightUnit unit;

  /// In kilograms, heaviest first.
  final List<num> plates;
  final TextEditingController newPlate;
  final VoidCallback onAdd;
  final ValueChanged<num> onRemove;

  /// Why the plate just typed was not added.
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsPlatesListHint,
            style: AppText.caption.copyWith(color: c.mu),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final plate in plates)
                _PlatePill(
                  label: weightLabel(l10n, unit, plate),
                  // The calculator needs at least one plate.
                  onRemove: plates.length > 1 ? () => onRemove(plate) : null,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.settingsPlatesAddHint,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
              ),
              WeightField(
                key: const ValueKey('plates_new'),
                controller: newPlate,
                unit: unit,
                onSubmitted: onAdd,
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.field),
                  ),
                  textStyle: AppText.cardTitleSm,
                ),
                child: Text(l10n.settingsPlatesAdd),
              ),
            ],
          ),
          if (problem != null) ...[
            const SizedBox(height: 8),
            Text(problem!, style: AppText.caption.copyWith(color: c.rd)),
          ],
        ],
      ),
    );
  }
}

class _PlatePill extends StatelessWidget {
  const _PlatePill({required this.label, required this.onRemove});

  final String label;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Semantics(
      button: onRemove != null,
      label: onRemove == null ? label : l10n.settingsPlatesRemove(label),
      excludeSemantics: true,
      child: Material(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onRemove == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onRemove!();
                },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AppText.counter.copyWith(color: c.tx)),
                const SizedBox(width: 6),
                Icon(
                  Icons.close_rounded,
                  size: 15,
                  color: onRemove == null ? Colors.transparent : c.li,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
