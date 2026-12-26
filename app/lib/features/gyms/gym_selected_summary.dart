import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/gym/equipment_catalogue.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/equipment_glyph.dart';
import '../common/stats/gym_item_labels.dart';
import 'gym_editor_logic.dart';
import 'gym_widgets.dart';

/// What the gym has, read at a glance over the long list of tiles: the
/// ticked items by category, each as its drawing and name. Folded to the
/// first two of each category when there are many. A tap on an item shows it in the list
/// ([onShow]), where it is ticked off; the summary only reads.
class GymSelectedSummary extends StatefulWidget {
  const GymSelectedSummary({
    required this.draft,
    required this.onShow,
    super.key,
  });

  final GymDraft draft;
  final ValueChanged<String> onShow;

  @override
  State<GymSelectedSummary> createState() => _GymSelectedSummaryState();
}

class _GymSelectedSummaryState extends State<GymSelectedSummary> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final all = widget.draft.selectedByCategory;
    if (all.isEmpty) {
      return Padding(
        key: const Key('gym_summary_empty'),
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
        child: Text(
          l10n.gymSummaryEmpty,
          style: AppText.caption.copyWith(color: c.mu),
        ),
      );
    }
    final count = widget.draft.equipment.length;
    final foldable = count > summaryFoldedCount;
    final shown = summaryShown(all, expanded: _expanded);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GymCard(
        key: const Key('gym_summary'),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final MapEntry(key: category, value: items) in shown.entries)
              _CategoryLine(
                category: category,
                items: items,
                hidden: all[category]!.length - items.length,
                onShow: widget.onShow,
              ),
            if (foldable)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const Key('gym_summary_toggle'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: Text(
                    _expanded
                        ? l10n.gymSummaryShowLess
                        : l10n.gymSummaryShowAll(count),
                  ),
                ),
              )
            else
              const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

/// One category of the summary: its name, then its items flowing on.
class _CategoryLine extends StatelessWidget {
  const _CategoryLine({
    required this.category,
    required this.items,
    required this.hidden,
    required this.onShow,
  });

  final EquipmentCategory category;
  final List<CatalogueItem> items;

  /// How many items of the category the folded summary leaves out.
  final int hidden;
  final ValueChanged<String> onShow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            categoryLabel(l10n, category),
            style: AppText.caption.copyWith(
              color: c.mu,
              fontWeight: FontWeight.w600,
            ),
          ),
          Wrap(
            spacing: 4,
            children: [
              for (final item in items)
                _SummaryItem(item: item, onTap: () => onShow(item.id)),
              if (hidden > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 5,
                  ),
                  child: Text(
                    l10n.gymSummaryMore(hidden),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// An item of the summary: its drawing and name, no frame around it.
class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.item, required this.onTap});

  final CatalogueItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      key: Key('gym_summary_${item.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            EquipmentGlyph(item.id, color: c.acd, size: 18),
            const SizedBox(width: 5),
            Text(
              gymItemLabel(AppLocalizations.of(context), item.id) ?? item.name,
              style: AppText.secondary.copyWith(color: c.tx),
            ),
          ],
        ),
      ),
    );
  }
}
