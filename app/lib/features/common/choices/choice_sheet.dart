import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../option_sheet.dart';
import 'choice_group_heading.dart';
import 'value_row.dart';

/// Opens a bottom sheet that holds its own pages: what [builder] builds
/// is the first page, and [pushChoiceList] pushes a list onto it inside
/// the sheet (`‹ Filter   Muscle`). [closeChoiceSheet] closes the whole
/// sheet with a result.
Future<R?> showChoiceSheet<R>(
  BuildContext context, {
  required WidgetBuilder builder,
  double heightFactor = 0.82,
}) => showModalBottomSheet<R>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (sheetContext) => _ChoiceSheetScope(
    close: (result) => Navigator.of(sheetContext).pop(result),
    child: SizedBox(
      height: MediaQuery.sizeOf(sheetContext).height * heightFactor,
      child: Navigator(
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
      ),
    ),
  ),
);

/// Closes the sheet opened by [showChoiceSheet] from any of its pages.
void closeChoiceSheet<R>(BuildContext context, [R? result]) {
  final scope = context.getInheritedWidgetOfExactType<_ChoiceSheetScope>();
  if (scope != null) {
    scope.close(result);
  } else {
    Navigator.of(context).pop(result);
  }
}

class _ChoiceSheetScope extends InheritedWidget {
  const _ChoiceSheetScope({required this.close, required super.child});

  final void Function(Object? result) close;

  @override
  bool updateShouldNotify(_ChoiceSheetScope oldWidget) => false;
}

/// The top of a sheet page: an action on the left (Cancel, Reset, or
/// back), the title in the middle, an action on the right (Done).
class SheetHeader extends StatelessWidget {
  const SheetHeader({
    required this.title,
    this.leading,
    this.trailing,
    super.key,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: AppText.section.copyWith(color: c.tx),
      ),
    );
    // At large text the title takes the whole width under the actions,
    // so a long word is not broken in the middle.
    if (isLargeText(context)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (leading != null || trailing != null)
              Row(children: [?leading, const Spacer(), ?trailing]),
            heading,
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: leading ?? const SizedBox.shrink(),
            ),
          ),
          // Tight, so the actions keep their thirds and sit at the edges.
          Expanded(flex: 2, child: heading),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: trailing ?? const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pushes a list inside the sheet of [showChoiceSheet]. One choice: a
/// tap tells [onChanged] and goes back. With [multiple], taps tick and
/// untick and tell [onChanged] each time; back goes back. With
/// [doneLabel], the header gets that action on the right
/// (`choice_list_done`): it tells [onDone] what is ticked, and is off
/// while nothing is.
///
/// With [multiple] the header also gets Clear on the right (when there is
/// no [doneLabel]) while anything is ticked, and with [tickGroups] the
/// heading of a group ticks or unticks every option of it.
Future<void> pushChoiceList<T>(
  BuildContext context, {
  required String title,
  required String backLabel,
  required List<SheetOptionGroup<T>> groups,
  required Set<T> selected,
  required ValueChanged<Set<T>> onChanged,
  bool multiple = false,
  bool tickGroups = false,
  String? noneLabel,
  String? doneLabel,
  ValueChanged<Set<T>>? onDone,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => ChoiceListPage<T>(
      title: title,
      backLabel: backLabel,
      groups: groups,
      selected: selected,
      onChanged: onChanged,
      multiple: multiple,
      tickGroups: tickGroups,
      noneLabel: noneLabel,
      doneLabel: doneLabel,
      onDone: onDone,
    ),
  ),
);

/// A list to pick from, pushed inside a sheet: a tick on what is chosen.
class ChoiceListPage<T> extends StatefulWidget {
  const ChoiceListPage({
    required this.title,
    required this.backLabel,
    required this.groups,
    required this.selected,
    required this.onChanged,
    this.multiple = false,
    this.tickGroups = false,
    this.noneLabel,
    this.doneLabel,
    this.onDone,
    super.key,
  });

  final String title;
  final String backLabel;

  /// An action on the right of the header; see [pushChoiceList].
  final String? doneLabel;
  final ValueChanged<Set<T>>? onDone;
  final List<SheetOptionGroup<T>> groups;
  final Set<T> selected;
  final ValueChanged<Set<T>> onChanged;
  final bool multiple;

  /// With [multiple], a tap on a group's heading ticks all of the group,
  /// or unticks it when all of it is ticked.
  final bool tickGroups;

  /// A first row for nothing chosen (`Any muscle`).
  final String? noneLabel;

  @override
  State<ChoiceListPage<T>> createState() => _ChoiceListPageState<T>();
}

class _ChoiceListPageState<T> extends State<ChoiceListPage<T>> {
  late final _selected = {...widget.selected};

  /// Ticks every option of [group], or unticks them all when every one
  /// is ticked already.
  void _tapGroup(SheetOptionGroup<T> group) {
    final values = [for (final option in group.options) option.value];
    setState(() {
      if (values.every(_selected.contains)) {
        _selected.removeAll(values);
      } else {
        _selected.addAll(values);
      }
    });
    widget.onChanged({..._selected});
  }

  void _clear() {
    setState(_selected.clear);
    widget.onChanged(const {});
  }

  void _tap(T? value) {
    setState(() {
      if (value == null) {
        _selected.clear();
      } else if (!widget.multiple) {
        _selected
          ..clear()
          ..add(value);
      } else if (!_selected.remove(value)) {
        _selected.add(value);
      }
    });
    widget.onChanged({..._selected});
    if (!widget.multiple) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final noneLabel = widget.noneLabel;
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(
            title: widget.title,
            leading: TextButton.icon(
              key: const Key('choice_list_back'),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.chevron_left_rounded),
              label: Text(widget.backLabel, maxLines: 1),
            ),
            trailing: _done() ?? _clearButton(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                if (noneLabel != null)
                  _group(context, null, [
                    _row(context, noneLabel, null, _selected.isEmpty),
                  ]),
                for (final group in widget.groups)
                  if (group.options.isNotEmpty)
                    _group(context, _heading(group), [
                      for (final option in group.options)
                        _row(
                          context,
                          option.label,
                          option,
                          _selected.contains(option.value),
                        ),
                    ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The title of [group]; one that ticks the group when that is on.
  Widget? _heading(SheetOptionGroup<T> group) {
    final title = group.title;
    if (title == null) return null;
    if (!widget.multiple || !widget.tickGroups) {
      return ChoiceGroupHeading(title: title);
    }
    final ticked = group.options.where((o) => _selected.contains(o.value));
    return ChoiceGroupHeading(
      title: title,
      tick: ticked.isEmpty
          ? GroupTick.none
          : (ticked.length == group.options.length
                ? GroupTick.all
                : GroupTick.some),
      onTap: () => _tapGroup(group),
    );
  }

  Widget? _clearButton() {
    if (!widget.multiple || _selected.isEmpty) return null;
    return TextButton(
      key: const Key('choice_list_clear'),
      onPressed: _clear,
      child: Text(AppLocalizations.of(context).choiceClear, maxLines: 1),
    );
  }

  Widget? _done() {
    final label = widget.doneLabel;
    final onDone = widget.onDone;
    if (label == null || onDone == null) return null;
    return TextButton(
      key: const Key('choice_list_done'),
      onPressed: _selected.isEmpty ? null : () => onDone({..._selected}),
      child: Text(label, maxLines: 1),
    );
  }

  Widget _group(BuildContext context, Widget? heading, List<Widget> rows) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading ?? const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: c.bd),
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(AppRadii.card),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0)
                    Divider(height: 1, indent: 16, color: c.divider),
                  row,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    SheetOption<T>? option,
    bool isSelected,
  ) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        key: Key('choice_option_${option?.value ?? 'none'}'),
        onTap: () => _tap(option?.value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
          child: Row(
            children: [
              if (option?.leading case final leading?) ...[
                leading,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(label, style: AppText.bodyLg.copyWith(color: c.tx)),
              ),
              if (option?.count case final count?) ...[
                Text('$count', style: AppText.caption.copyWith(color: c.li)),
                const SizedBox(width: 10),
              ],
              SizedBox(
                width: 22,
                child: isSelected
                    ? Icon(Icons.check_rounded, color: c.ac, size: 22)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
