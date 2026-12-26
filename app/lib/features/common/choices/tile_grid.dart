import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'value_row.dart';

/// One tile of a [TileGrid]: something recognised by its icon.
class TileGridItem<T> {
  const TileGridItem({
    required this.value,
    required this.label,
    required this.icon,
    this.key,
    this.locked = false,
    this.muted = false,
    this.hint,
  });

  final T value;
  final String label;

  /// Usually an `Icon` or an `EquipmentGlyph`; it is drawn in a tinted
  /// rounded square above the label.
  final Widget icon;

  /// A key for the tile, for tests and for keeping state.
  final Key? key;

  /// Always chosen and cannot be changed (a lock instead of the tick).
  final bool locked;

  /// Quieter: something less likely here, such as an activity the
  /// current gym has no machine for. It can still be tapped.
  final bool muted;

  /// Read out after the label, such as why a tile is locked.
  final String? hint;
}

/// A grid of equal tiles, each an icon over a short label, for things to
/// start or plan that are recognised by their picture (cardio activities,
/// equipment, the type of a planned activity).
///
/// - Without [selected] the tiles are actions: a tap calls [onTap] and
///   nothing stays marked (start a run).
/// - With [selected] the tiles are a choice: the chosen ones have an
///   accent border and fill, and with [multiple] a tick in the corner.
///   [onTap] is told which tile was tapped; the caller changes
///   [selected].
///
/// Every tile of a row is as tall as the tallest one. Labels take at most
/// two lines. At large text sizes the grid drops to two columns, then one.
class TileGrid<T> extends StatelessWidget {
  const TileGrid({
    required this.items,
    required this.onTap,
    this.selected,
    this.multiple = false,
    this.columns = 3,
    this.spacing = 10,
    this.dense = false,
    super.key,
  });

  final List<TileGridItem<T>> items;
  final ValueChanged<T> onTap;
  final Set<T>? selected;
  final bool multiple;

  /// Columns at the usual text size.
  final int columns;
  final double spacing;

  /// Smaller labels and padding, for long lists of many tiles.
  final bool dense;

  /// The columns used at [textScale]: fewer as the text grows.
  static int columnsFor(int columns, double textScale) => switch (textScale) {
    >= 2.6 => 1,
    >= stackedTextScale => columns < 2 ? columns : 2,
    _ => columns,
  };

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final perRow = columnsFor(columns, scale);
    final rows = <List<TileGridItem<T>>>[
      for (var i = 0; i < items.length; i += perRow)
        items.sublist(i, (i + perRow).clamp(0, items.length)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) SizedBox(height: spacing),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < perRow; i++) ...[
                  if (i > 0) SizedBox(width: spacing),
                  Expanded(
                    child: i < row.length
                        ? _Tile<T>(
                            item: row[i],
                            isSelected: selected?.contains(row[i].value),
                            showsTick: multiple,
                            dense: dense,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              onTap(row[i].value);
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Tile<T> extends StatelessWidget {
  const _Tile({
    required this.item,
    required this.isSelected,
    required this.showsTick,
    required this.dense,
    required this.onTap,
  });

  final TileGridItem<T> item;
  final bool dense;

  /// `null` for an action tile.
  final bool? isSelected;
  final bool showsTick;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final on = (isSelected ?? false) || item.locked;
    final muted = item.muted && !on;
    final onTap = item.locked ? null : this.onTap;
    final radius = BorderRadius.circular(AppRadii.tile - 4);
    return Semantics(
      key: item.key,
      button: true,
      selected: isSelected,
      label: item.label,
      hint: item.hint,
      onTap: onTap,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: on ? c.acl : c.card,
          borderRadius: radius,
          border: Border.all(color: on ? c.ac : c.bd, width: on ? 1.5 : 1),
          boxShadow: on ? null : context.shadows.card,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              // The content fills the tile, so a short label is centred
              // like a long one.
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: dense
                      ? const EdgeInsets.fromLTRB(6, 10, 6, 8)
                      : const EdgeInsets.fromLTRB(8, 14, 8, 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: on
                              ? c.card
                              : muted
                              ? c.li.withValues(alpha: 0.12)
                              : c.bll,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconTheme.merge(
                          data: IconThemeData(
                            color: on
                                ? c.acd
                                : muted
                                ? c.li
                                : c.bl,
                          ),
                          child: item.icon,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: (dense ? AppText.caption : AppText.cardTitleSm)
                            .copyWith(
                              color: muted ? c.mu : c.tx,
                              fontWeight: dense
                                  ? FontWeight.w500
                                  : FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
                if ((showsTick && on) || item.locked)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Icon(
                      item.locked
                          ? Icons.lock_rounded
                          : Icons.check_circle_rounded,
                      size: 20,
                      color: c.ac,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
