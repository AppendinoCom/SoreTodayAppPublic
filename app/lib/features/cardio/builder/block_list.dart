import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_block.dart';
import '../../../domain/settings/distance_unit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../cardio_segments_view.dart';
import 'builder_text.dart';

/// The blocks of a session in order, each a row with its colour, name
/// and shape: a tap opens it, the handle drags it, a swipe removes it.
class BlockList extends StatelessWidget {
  const BlockList({
    required this.blocks,
    required this.unit,
    required this.onTap,
    required this.onMove,
    required this.onRemove,
    super.key,
  });

  final List<CardioBlock> blocks;
  final DistanceUnit unit;
  final ValueChanged<int> onTap;

  /// From one index to the one it lands on once taken out.
  final void Function(int from, int to) onMove;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) => ReorderableListView(
    key: const Key('builder_blocks'),
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    buildDefaultDragHandles: false,
    onReorderItem: onMove,
    children: [
      for (final (i, block) in blocks.indexed)
        _BlockRow(
          key: ObjectKey((i, block)),
          index: i,
          block: block,
          unit: unit,
          onTap: () => onTap(i),
          onRemove: () => onRemove(i),
        ),
    ],
  );
}

class _BlockRow extends StatelessWidget {
  const _BlockRow({
    required this.index,
    required this.block,
    required this.unit,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  final int index;
  final CardioBlock block;
  final DistanceUnit unit;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final colors = switch (block) {
      StepBlock(:final kind) => [segmentColor(c, kind)],
      IntervalBlock(:final work, :final rest) => [
        segmentColor(c, work.kind),
        segmentColor(c, rest.kind),
      ],
    };
    return Dismissible(
      key: ObjectKey(('dismiss', index, block)),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: c.rd.withValues(alpha: 0.15),
        child: Icon(Icons.delete_outline_rounded, color: c.rd),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          color: c.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.cardSm),
            side: BorderSide(color: c.bd),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('builder_block_$index'),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
              child: Row(
                children: [
                  _Swatch(colors: colors),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          blockName(l10n, block),
                          style: AppText.cardTitleSm.copyWith(color: c.tx),
                        ),
                        Text(
                          blockLine(l10n, block, unit, l10n.localeName),
                          style: AppText.secondary.copyWith(
                            color: c.mu,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    child: Tooltip(
                      message: l10n.builderReorder,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.drag_handle_rounded, color: c.li),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The block's colour; an interval set shows its work and rest colours.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.colors});

  final List<Color> colors;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final color in colors)
        Container(
          width: 6,
          height: 36 / colors.length - (colors.length > 1 ? 1 : 0),
          margin: EdgeInsets.only(bottom: colors.length > 1 ? 2 : 0),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
    ],
  );
}
