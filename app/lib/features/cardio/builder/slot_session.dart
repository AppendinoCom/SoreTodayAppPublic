import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/cardio/cardio_block.dart';
import '../../../domain/cardio/cardio_modality.dart';
import '../../../domain/cardio/cardio_plan.dart';
import '../../../domain/cardio/cardio_template.dart';
import '../../../domain/model/slot.dart';
import '../../common/cardio_text.dart';
import 'session_builder.dart';

/// The session of a cardio slot in the routine and program editors, in
/// the same builder the start sheet has: the slot's sets read as blocks,
/// and every change written back as sets ([slotWithBlocks]).
class SlotSessionBuilder extends ConsumerStatefulWidget {
  const SlotSessionBuilder({
    required this.slot,
    required this.onChanged,
    super.key,
  });

  final Slot slot;
  final ValueChanged<Slot> onChanged;

  @override
  ConsumerState<SlotSessionBuilder> createState() => _SlotSessionState();
}

class _SlotSessionState extends ConsumerState<SlotSessionBuilder> {
  late List<CardioBlock> _blocks = blocksOfSets(widget.slot.sets);
  late CardioTemplate _template = templateOfBlocks(_blocks);

  void _set(List<CardioBlock> blocks) {
    setState(() => _blocks = blocks);
    widget.onChanged(slotWithBlocks(widget.slot, blocks));
  }

  @override
  Widget build(BuildContext context) => SessionBuilder(
    template: _template,
    blocks: _blocks,
    unit: ref.watch(distanceUnitProvider),
    allowDistance: true,
    onTemplate: (template) {
      final minutes = (blocksSeconds(_blocks) / 60).round();
      setState(() => _template = template);
      // The modality only names the session; the slot keeps its exercise.
      _set(
        templateBlocks(
          template,
          CardioModality.other,
          minutes: minutes > 0 ? minutes : templateMinutes,
        ),
      );
    },
    onBlocks: _set,
  );
}
