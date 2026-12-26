import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/choices/choice_edit.dart';
import '../../../domain/model/choice_scale.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../stats/stats_widgets.dart';
import 'choice_look.dart';
import 'choice_presets_actions.dart';
import 'gym_bands_panel.dart';

/// Edits the list a slot's load is picked from: its values in order, each
/// with a colour, which way the list runs, and saved lists to start from
/// or to keep this one as. Every change goes to [onChanged] at once.
class ChoiceScaleEditor extends StatefulWidget {
  const ChoiceScaleEditor({
    required this.scale,
    required this.onChanged,
    super.key,
  });

  final ChoiceScale scale;
  final ValueChanged<ChoiceScale> onChanged;

  @override
  State<ChoiceScaleEditor> createState() => _ChoiceScaleEditorState();
}

class _ChoiceScaleEditorState extends State<ChoiceScaleEditor> {
  final _newValue = TextEditingController();

  /// Rows are keyed by a number of their own, so a row keeps its field
  /// while it moves or another one goes.
  late List<int> _keys = [
    for (var i = 0; i < widget.scale.values.length; i++) i,
  ];
  late int _nextKey = _keys.length;

  ChoiceScale get _scale => widget.scale;

  @override
  void didUpdateWidget(ChoiceScaleEditor old) {
    super.didUpdateWidget(old);
    final count = _scale.values.length;
    if (_keys.length == count) return;
    // A whole other list (a saved one picked): new rows throughout.
    _keys = [for (var i = 0; i < count; i++) _nextKey++];
  }

  @override
  void dispose() {
    _newValue.dispose();
    super.dispose();
  }

  void _add() {
    final next = addChoice(_scale, _newValue.text);
    if (identical(next, _scale)) return;
    _keys = [..._keys, _nextKey++];
    _newValue.clear();
    widget.onChanged(next);
  }

  void _remove(int index) {
    _keys = [..._keys]..removeAt(index);
    widget.onChanged(removeChoice(_scale, index));
  }

  void _move(int from, int target) {
    final key = _keys[from];
    _keys = [..._keys]
      ..removeAt(from)
      ..insert(target, key);
    widget.onChanged(moveChoice(_scale, from, target));
  }

  Future<void> _pickColour(int index) async {
    final value = _scale.values[index];
    final picked = await showColourSheet(context, value);
    if (picked == null || !mounted) return;
    widget.onChanged(
      recolorChoice(_scale, index, picked.isEmpty ? null : picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_scale.isGymBands) {
      return GymBandsPanel(scale: _scale, onChanged: widget.onChanged);
    }
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final label = AppText.caption.copyWith(
      color: c.mu,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(l10n.choiceValues, style: label),
        ),
        if (_scale.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
            child: Text(
              l10n.choiceEmpty,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: _scale.values.length,
          onReorderItem: _move,
          itemBuilder: (context, index) => _ValueRow(
            key: ValueKey(_keys[index]),
            index: index,
            value: _scale.values[index],
            onRename: (text) =>
                widget.onChanged(renameChoice(_scale, index, text)),
            onColour: () => _pickColour(index),
            onRemove: () => _remove(index),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('choice.new'),
                controller: _newValue,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(hintText: l10n.choiceNewHint),
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: l10n.choiceAdd,
              icon: const Icon(Icons.add_rounded),
              onPressed: _add,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 2, top: 14, bottom: 6),
          child: Text(l10n.choiceLaterIs, style: label),
        ),
        SegmentedPicker<ScaleDirection>(
          values: ScaleDirection.values,
          selected: _scale.direction,
          onChanged: (direction) =>
              widget.onChanged(withDirection(_scale, direction)),
          labelOf: (direction) => switch (direction) {
            ScaleDirection.harder => l10n.choiceHarder,
            ScaleDirection.easier => l10n.choiceEasier,
          },
        ),
        const SizedBox(height: 8),
        ChoicePresetActions(scale: _scale, onPicked: widget.onChanged),
      ],
    );
  }
}

/// One value: its colour, its label to rename it by, a button to remove
/// it and a handle to drag it to another place.
class _ValueRow extends StatefulWidget {
  const _ValueRow({
    required this.index,
    required this.value,
    required this.onRename,
    required this.onColour,
    required this.onRemove,
    super.key,
  });

  final int index;
  final ChoiceValue value;
  final ValueChanged<String> onRename;
  final VoidCallback onColour;
  final VoidCallback onRemove;

  @override
  State<_ValueRow> createState() => _ValueRowState();
}

class _ValueRowState extends State<_ValueRow> {
  late final _label = TextEditingController(text: widget.value.label);
  final _focus = FocusNode();

  /// A rename is taken when the field is left, not on every letter: the
  /// old label is remembered for the sets logged under it, and the letters
  /// on the way are no labels.
  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  @override
  void didUpdateWidget(_ValueRow old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && _label.text != widget.value.label) {
      _label.text = widget.value.label;
    }
  }

  void _commit() {
    final text = _label.text.trim();
    if (text.isEmpty) {
      _label.text = widget.value.label;
      return;
    }
    if (text != widget.value.label) widget.onRename(text);
  }

  @override
  void dispose() {
    _label.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final label = widget.value.label;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.choiceColour(label),
            onPressed: widget.onColour,
            icon: ChoiceSwatch(color: widget.value.color, size: 22),
          ),
          Expanded(
            child: TextField(
              controller: _label,
              focusNode: _focus,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.choiceLabelHint),
              onSubmitted: (_) => _commit(),
            ),
          ),
          IconButton(
            tooltip: l10n.choiceRemove(label),
            icon: Icon(Icons.close_rounded, color: c.mu),
            onPressed: widget.onRemove,
          ),
          ReorderableDragStartListener(
            index: widget.index,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.drag_indicator_rounded, color: c.li),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for the colour of [value]. An empty text is no colour; `null` is
/// the sheet left without a choice.
Future<String?> showColourSheet(BuildContext context, ChoiceValue value) =>
    showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.choiceColour(value.label),
                  style: AppText.section.copyWith(color: context.c.tx),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final hex in choiceSwatches)
                      IconButton(
                        key: ValueKey('swatch.$hex'),
                        isSelected: hex == value.color,
                        onPressed: () => Navigator.of(context).pop(hex),
                        icon: Stack(
                          alignment: Alignment.center,
                          children: [
                            ChoiceSwatch(color: hex, size: 30),
                            if (hex == value.color)
                              const Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(''),
                  child: Text(l10n.choiceNoColour),
                ),
              ],
            ),
          ),
        );
      },
    );
