import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/gym/equipment_catalogue.dart';
import '../../domain/gym/gym.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/tile_grid.dart';
import '../common/equipment_glyph.dart';
import '../common/stats/gym_item_labels.dart';
import 'gym_editor_logic.dart';
import 'gym_weights_sheet.dart';
import 'gym_widgets.dart';

/// A label over a part of the editor.
class EditorLabel extends StatelessWidget {
  const EditorLabel(this.text, {this.trailing, super.key});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 0, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: AppText.secondary.copyWith(
              fontWeight: FontWeight.w500,
              color: context.c.mu,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// The presets a new gym can start from, side by side to scroll.
class PresetRow extends StatelessWidget {
  const PresetRow({required this.onPreset, super.key});

  final ValueChanged<GymPreset> onPreset;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 104,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      itemCount: GymPreset.values.length,
      separatorBuilder: (context, index) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final preset = GymPreset.values[index];
        return SizedBox(
          width: 128,
          child: PresetTile(
            key: Key('gym_preset_${preset.name}'),
            preset: preset,
            onTap: () => onPreset(preset),
          ),
        );
      },
    ),
  );
}

/// One category of the catalogue: its name and count, a button to tick
/// all of it or none, and its items as a grid of drawings.
class CategorySection extends StatelessWidget {
  const CategorySection({
    required this.category,
    required this.items,
    required this.draft,
    required this.onToggle,
    required this.onAll,
    this.tileKeyOf,
    super.key,
  });

  final EquipmentCategory category;

  /// A key for the drawing of an item's tile, to find it again.
  final GlobalKey Function(String id)? tileKeyOf;

  /// The items shown: all of the category, or those a search found.
  final List<CatalogueItem> items;
  final GymDraft draft;
  final ValueChanged<String> onToggle;
  final ValueChanged<bool> onAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final total = itemsOf(category).length;
    final hasAll = draft.hasAllOf(category);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          key: Key('gym_category_${category.name}'),
          padding: const EdgeInsets.fromLTRB(4, 16, 0, 6),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: categoryLabel(l10n, category),
                    children: [
                      TextSpan(
                        text:
                            '  ${l10n.gymGroupCount(draft.selectedIn(category), total)}',
                        style: AppText.caption.copyWith(color: c.li),
                      ),
                    ],
                  ),
                  style: AppText.secondary.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.tx,
                  ),
                ),
              ),
              TextButton(
                key: Key('gym_group_${category.name}'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => onAll(!hasAll),
                child: Text(hasAll ? l10n.gymSelectNone : l10n.gymSelectAll),
              ),
            ],
          ),
        ),
        TileGrid<String>(
          dense: true,
          spacing: 8,
          multiple: true,
          selected: {
            for (final item in items)
              if (draft.has(item.id)) item.id,
          },
          onTap: onToggle,
          items: [
            for (final item in items)
              TileGridItem(
                key: Key('gym_equipment_${item.id}'),
                value: item.id,
                label: gymItemLabel(l10n, item.id) ?? item.name,
                icon: EquipmentGlyph(
                  item.id,
                  key: tileKeyOf?.call(item.id),
                  color: draft.has(item.id) ? c.acd : c.bl,
                  size: 28,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The weights of the ticked items that carry any: a row for each kind
/// that opens its editor.
class WeightsSection extends StatelessWidget {
  const WeightsSection({
    required this.draft,
    required this.unit,
    required this.settings,
    required this.onChanged,
    super.key,
  });

  final GymDraft draft;
  final WeightUnit unit;
  final PlatesConfig settings;
  final ValueChanged<GymWeights> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final kinds = draft.weightKinds;
    if (kinds.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorLabel(l10n.gymWeights),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            l10n.gymWeightsHint,
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ),
        GymCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (index, kind) in kinds.indexed) ...[
                if (index > 0) Divider(height: 1, color: c.bd),
                ListTile(
                  key: Key('gym_weights_${kind.name}'),
                  title: Text(
                    weightKindLabel(l10n, kind),
                    style: AppText.bodyLg.copyWith(color: c.tx),
                  ),
                  subtitle: Text(
                    weightKindSummary(
                      l10n,
                      unit,
                      draft.weights,
                      kind,
                      settings,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: c.li),
                  onTap: () async {
                    final changed = await showGymWeightsSheet(
                      context,
                      kind: kind,
                      weights: draft.weights,
                      unit: unit,
                      settings: settings,
                    );
                    if (changed != null) onChanged(changed);
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
