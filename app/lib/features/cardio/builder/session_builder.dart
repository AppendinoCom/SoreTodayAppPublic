import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/cardio/cardio_block.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/cardio/cardio_template.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import '../../common/notice/notice.dart';
import '../../common/choices/choice_group.dart';
import '../../common/choices/value_row.dart';
import '../../common/option_sheet.dart';
import 'block_list.dart';
import 'block_sheet.dart';
import 'builder_eyebrow.dart';
import 'builder_text.dart';
import 'shape_strip.dart';

/// A cardio session built from blocks: the templates on top (a template
/// only fills in blocks), the total time and the session's shape, then
/// the blocks (tap to edit, drag to reorder, swipe to remove) and *Add
/// block*. Holds no state: the session is [template] and [blocks], and
/// every change goes out through [onTemplate] and [onBlocks].
class SessionBuilder extends StatelessWidget {
  const SessionBuilder({
    required this.template,
    required this.blocks,
    required this.unit,
    required this.onTemplate,
    required this.onBlocks,
    this.note,
    this.allowDistance = false,
    super.key,
  });

  /// Whether a steady part may be set by distance (the activity has one).
  final bool allowDistance;

  final CardioTemplate template;
  final List<CardioBlock> blocks;
  final DistanceUnit unit;

  /// A template picked: the caller fills in its blocks.
  final ValueChanged<CardioTemplate> onTemplate;
  final ValueChanged<List<CardioBlock>> onBlocks;

  /// A muted line under the templates, as on a day Readiness is low.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final segments = segmentsOfBlocks(blocks);
    return Column(
      key: const Key('session_builder'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceGroup(
          children: [
            ValueRow(
              key: const Key('builder_template'),
              label: l10n.builderStartFrom,
              value: templateLabel(l10n, template),
              onTap: () => _pickTemplate(context),
            ),
          ],
        ),
        if (note case final note?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              note,
              key: const Key('builder_note'),
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: BuilderEyebrow(l10n.builderBlocks)),
            Text(
              l10n.builderTotal(formatStopwatch(blocksSeconds(blocks))),
              key: const Key('builder_total'),
              style: AppText.cardTitleSm.copyWith(
                color: c.tx,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        if (segments.isNotEmpty) ...[
          const SizedBox(height: 4),
          ShapeStrip(segments: segments),
          const SizedBox(height: 10),
        ],
        if (blocks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.builderEmpty,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ),
        BlockList(
          blocks: blocks,
          unit: unit,
          onTap: (i) => _edit(context, i),
          onMove: (from, to) => onBlocks(withBlockMoved(blocks, from, to)),
          onRemove: (i) => _remove(context, i),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('builder_add'),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.builderAddBlock),
            onPressed: () => _add(context),
          ),
        ),
      ],
    );
  }

  Future<void> _pickTemplate(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showOptionSheet<CardioTemplate>(
      context,
      title: l10n.builderStartFrom,
      groups: [
        SheetOptionGroup([
          for (final t in CardioTemplate.values)
            SheetOption(t, templateLabel(l10n, t)),
        ]),
      ],
      selected: {template},
    );
    final chosen = picked?.firstOrNull;
    if (chosen != null) onTemplate(chosen);
  }

  Future<void> _edit(BuildContext context, int index) {
    var current = blocks;
    return showBlockSheet(
      context,
      block: blocks[index],
      unit: unit,
      allowDistance: allowDistance,
      onChanged: (block) {
        current = [...current]..[index] = block;
        onBlocks(current);
      },
      onRemove: () => _remove(context, index, from: current),
    );
  }

  void _remove(BuildContext context, int index, {List<CardioBlock>? from}) {
    final l10n = AppLocalizations.of(context);
    final before = from ?? blocks;
    final removed = before[index];
    onBlocks([...before]..removeAt(index));
    Notices.of(context).undo(
      l10n.builderBlockRemoved(blockName(l10n, removed)),
      onUndo: () => onBlocks(before),
    );
  }

  Future<void> _add(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final block = await showModalBottomSheet<CardioBlock>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Column(
          key: const Key('builder_add_sheet'),
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (key, label, block) in [
              (
                'warmup',
                l10n.cardioSegWarmup,
                newStepBlock(SegmentKind.warmup),
              ),
              (
                'steady',
                l10n.cardioSegSteady,
                newStepBlock(SegmentKind.steady),
              ),
              ('interval', l10n.builderIntervalSet, newIntervalBlock()),
              (
                'cooldown',
                l10n.cardioSegCooldown,
                newStepBlock(SegmentKind.cooldown),
              ),
            ])
              ListTile(
                key: Key('builder_add_$key'),
                title: Text(label),
                onTap: () => Navigator.of(context).pop(block),
              ),
          ],
        ),
      ),
    );
    if (block == null || !context.mounted) return;
    final added = withBlockAdded(blocks, block);
    onBlocks(added);
    var current = added;
    final index = added.indexOf(block);
    await showBlockSheet(
      context,
      block: block,
      unit: unit,
      allowDistance: allowDistance,
      onChanged: (changed) {
        current = [...current]..[index] = changed;
        onBlocks(current);
      },
      onRemove: () => onBlocks([...current]..removeAt(index)),
    );
  }
}
