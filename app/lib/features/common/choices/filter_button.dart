import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';

/// The button that opens the filters of a list, with a badge counting
/// the filters that are on.
class FilterButton extends StatelessWidget {
  const FilterButton({required this.count, required this.onTap, super.key});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Semantics(
      button: true,
      label: l10n.choiceFilterLabel(count),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.field + 4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.filter_list_rounded, size: 20, color: c.acd),
                  const SizedBox(width: 6),
                  Text(
                    l10n.choiceFilter,
                    maxLines: 1,
                    style: AppText.cardTitleSm.copyWith(
                      color: c.acd,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (count > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      key: const Key('filter_button_badge'),
                      constraints: const BoxConstraints(minWidth: 22),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.ac,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        '$count',
                        textAlign: TextAlign.center,
                        style: AppText.secondary.copyWith(
                          color: c.onAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The filters that are on, in one line (`Showing Chest · Dumbbell`),
/// and Clear. Nothing when [parts] is empty.
class FilterSummary extends StatelessWidget {
  const FilterSummary({required this.parts, required this.onClear, super.key});

  final List<String> parts;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (parts.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: '${l10n.choiceShowing} ',
              children: [
                TextSpan(
                  text: parts.join(' · '),
                  style: TextStyle(color: c.tx, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            key: const Key('filter_summary'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ),
        TextButton(
          key: const Key('filter_summary_clear'),
          onPressed: onClear,
          style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
          child: Text(l10n.libFilterClear),
        ),
      ],
    );
  }
}
