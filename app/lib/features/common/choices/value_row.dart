import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../option_sheet.dart';

/// From this text scale on, choice rows put their value under the label
/// instead of beside it, so both stay readable.
const stackedTextScale = 1.8;

/// Whether the text is scaled so far that rows should stack.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) / 10 >= stackedTextScale;

/// A row that shows the current value of a choice and opens the list to
/// change it (`Muscle   Chest ›`). Put it in a `ChoiceGroup`.
class ValueRow extends StatelessWidget {
  const ValueRow({
    required this.label,
    required this.value,
    required this.onTap,
    this.hint,
    this.leading,
    this.isPlaceholder = false,
    super.key,
  });

  final String label;

  /// The current value, always shown.
  final String value;
  final String? hint;
  final Widget? leading;

  /// Whether [value] stands for nothing chosen (`Any muscle`): it is then
  /// quieter.
  final bool isPlaceholder;

  /// `null` greys the row out.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final valueText = Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: isLargeText(context) ? TextAlign.start : TextAlign.end,
      style: AppText.bodyLg.copyWith(color: isPlaceholder ? c.li : c.mu),
    );
    final title = Text(
      label,
      style: AppText.bodyLg.copyWith(color: onTap == null ? c.li : c.tx),
    );
    final hint = this.hint;
    return Semantics(
      button: onTap != null,
      label: '$label, $value',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                if (leading case final leading?) ...[
                  leading,
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: isLargeText(context)
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [title, valueText, ?_hint(context, hint)],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: hint == null
                                  ? title
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [title, ?_hint(context, hint)],
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Flexible(child: valueText),
                          ],
                        ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _hint(BuildContext context, String? hint) => hint == null
      ? null
      : Text(hint, style: AppText.secondary.copyWith(color: context.c.mu));
}

/// Opens the list of [options] for a [ValueRow] and gives back the one
/// picked, or `null` when the sheet was left. For several picks use
/// `showOptionSheet` with `multiple`.
Future<T?> pickOne<T>(
  BuildContext context, {
  required String title,
  required List<SheetOption<T>> options,
  required T selected,
}) async {
  final picked = await showOptionSheet<T>(
    context,
    title: title,
    groups: [SheetOptionGroup(options)],
    selected: {selected},
  );
  return picked?.firstOrNull;
}
