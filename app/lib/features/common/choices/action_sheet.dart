import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'choice_sheet.dart';

/// One row of an action sheet: what it gives back, its words and icon.
/// A destructive row (delete, reset, discard) is drawn in red.
class SheetAction<T> {
  const SheetAction({
    required this.value,
    required this.label,
    this.icon,
    this.isDestructive = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool isDestructive;
}

/// Opens the app's menu: a sheet from the bottom with [actions] as rows
/// under an optional [title]. A tap closes it and gives back that row's
/// value; leaving it gives back `null`. Menus never drop down from the
/// corner they were opened from (see `no_popup_menus_test.dart`).
Future<T?> showActionSheet<T>(
  BuildContext context, {
  required List<SheetAction<T>> actions,
  String? title,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (sheet) => ActionSheetBody<T>(
    title: title,
    actions: actions,
    onPick: (value) => Navigator.of(sheet).pop(value),
  ),
);

/// What [showActionSheet] shows: the title, then a row per action.
class ActionSheetBody<T> extends StatelessWidget {
  const ActionSheetBody({
    required this.actions,
    required this.onPick,
    this.title,
    super.key,
  });

  final String? title;
  final List<SheetAction<T>> actions;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) {
    final heading = title;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (heading != null) SheetHeader(title: heading),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 12),
              children: [
                for (final action in actions)
                  _ActionRow(action: action, onTap: () => onPick(action.value)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow<T> extends StatelessWidget {
  const _ActionRow({required this.action, required this.onTap});

  final SheetAction<T> action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = action.isDestructive ? c.rd : c.tx;
    final icon = action.icon;
    return Semantics(
      button: true,
      child: InkWell(
        key: ValueKey('action_sheet_${action.value}'),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 22,
                    color: action.isDestructive ? c.rd : c.mu,
                  ),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Text(
                    action.label,
                    style: AppText.bodyLg.copyWith(color: color),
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

/// A button (`⋯` by default) that opens [showActionSheet] and tells
/// [onSelected] what was picked. [actions] is read when it opens, so the
/// rows match what is on screen right then.
class ActionSheetButton<T> extends StatelessWidget {
  const ActionSheetButton({
    required this.tooltip,
    required this.actions,
    required this.onSelected,
    this.title,
    this.icon = Icons.more_horiz_rounded,
    this.color,
    super.key,
  });

  final String tooltip;
  final String? title;
  final IconData icon;
  final Color? color;
  final List<SheetAction<T>> Function() actions;
  final ValueChanged<T> onSelected;

  Future<void> _open(BuildContext context) async {
    final picked = await showActionSheet<T>(
      context,
      title: title,
      actions: actions(),
    );
    if (picked != null) onSelected(picked);
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: () => _open(context),
    icon: Icon(icon, color: color ?? context.c.mu),
  );
}
