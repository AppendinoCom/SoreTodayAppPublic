import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/choices/choice_progress.dart';
import '../../domain/model/choice_scale.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/choice_look.dart';

/// The load of a set logged by choice: the picked value as a chip in its
/// colour. A tap opens the list to pick from, no keyboard. Empty, it shows
/// last time's value greyed, as a weight field shows last time's weight.
///
/// It edits [controller] like the text field it stands in for, so the set
/// row reads and logs it the same way as a load typed as text.
class ChoiceField extends StatelessWidget {
  const ChoiceField({
    required this.controller,
    required this.scale,
    required this.width,
    required this.hint,
    required this.onChanged,
    this.suggested,
    this.isEnabled = true,
    this.isDone = false,
    super.key,
  });

  final TextEditingController controller;
  final ChoiceScale scale;
  final double width;

  /// Last time's value, shown greyed while nothing is picked.
  final String? hint;
  final ValueChanged<String> onChanged;

  /// A value a tip suggests, marked in the list.
  final ChoiceValue? suggested;
  final bool isEnabled;
  final bool isDone;

  Future<void> _pick(BuildContext context) async {
    final picked = await showChoicePicker(
      context,
      scale: scale,
      current: controller.text.trim().isEmpty ? hint : controller.text,
      suggested: suggested,
    );
    if (picked == null) return;
    controller.text = picked;
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, text, _) {
        final picked = text.text.trim();
        final label = picked.isEmpty ? hint ?? '' : picked;
        final style = AppText.bodySm.copyWith(
          color: picked.isEmpty ? c.li : c.tx,
          fontWeight: picked.isEmpty ? FontWeight.w400 : FontWeight.w600,
        );
        return SizedBox(
          width: width,
          child: Material(
            color: isDone ? c.card.withValues(alpha: 0.6) : c.seg,
            borderRadius: BorderRadius.circular(AppRadii.field),
            child: InkWell(
              key: const ValueKey('choice.field'),
              borderRadius: BorderRadius.circular(AppRadii.field),
              onTap: isEnabled ? () => _pick(context) : null,
              child: Container(
                height: 40,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: label.isEmpty
                    ? Icon(Icons.unfold_more_rounded, size: 18, color: c.li)
                    : ChoiceChipLabel(
                        label: label,
                        value: scale.valueOf(label),
                        style: style,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Opens the list of [scale] to pick a set's value from, and gives back
/// the label picked, `''` to clear it, or `null` when the sheet was left.
Future<String?> showChoicePicker(
  BuildContext context, {
  required ChoiceScale scale,
  String? current,
  ChoiceValue? suggested,
}) => showModalBottomSheet<String>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final currentValue = scale.valueOf(current);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              l10n.choicePick,
              style: AppText.section.copyWith(color: c.tx),
            ),
          ),
          if (scale.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                l10n.choiceNoList,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
            ),
          for (final value in scale.values)
            ListTile(
              leading: ChoiceSwatch(color: value.color, size: 22),
              title: Text(value.label),
              selected: identical(value, currentValue),
              trailing: identical(value, suggested)
                  ? Icon(Icons.trending_up_rounded, color: c.ac)
                  : identical(value, currentValue)
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => Navigator.of(context).pop(value.label),
            ),
          if (current != null && current.trim().isNotEmpty)
            TextButton(
              onPressed: () => Navigator.of(context).pop(''),
              child: Text(l10n.choiceClear),
            ),
        ],
      ),
    );
  },
);

/// The line under a set that suggests the next harder value; a tap puts
/// it into the set's field.
class ChoiceTipLine extends StatelessWidget {
  const ChoiceTipLine({required this.tip, required this.onUse, super.key});

  final ChoiceTip tip;

  /// Puts the value into the field; `null` for a set that cannot change.
  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final reps = tip.reps ?? 0;
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 40),
      child: InkWell(
        onTap: onUse,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Icon(Icons.trending_up_rounded, size: 14, color: c.ac),
              const SizedBox(width: 4),
              ChoiceSwatch(color: tip.value.color, size: 10),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  l10n.choiceTip(reps, tip.from, tip.value.label),
                  style: AppText.caption.copyWith(color: c.ac),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
