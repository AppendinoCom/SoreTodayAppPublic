import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'sentence_case.dart';

/// One thing to choose in an option sheet.
class SheetOption<T> {
  const SheetOption(
    this.value,
    this.label, {
    this.count,
    this.leading,
    this.detail,
  });

  final T value;
  final String label;

  /// A line under the label saying what the option does.
  final String? detail;

  /// How many things the option stands for, shown next to it.
  final int? count;
  final Widget? leading;
}

/// Options under one heading; without a [title] they follow the ones
/// above with no heading.
class SheetOptionGroup<T> {
  const SheetOptionGroup(this.options, {this.title});

  final String? title;
  final List<SheetOption<T>> options;
}

/// Opens a sheet to choose from [groups] and gives back what is chosen,
/// or `null` when the sheet was left.
///
/// One choice: a tap chooses and closes; [noneLabel] adds a first row
/// that gives back nothing chosen. With [multiple], taps tick options and
/// a button, labelled by [doneLabel] for what is ticked, closes. A
/// [subtitle] says in a sentence under the title what is being chosen.
Future<Set<T>?> showOptionSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<SheetOptionGroup<T>> groups,
  Set<T> selected = const {},
  bool multiple = false,
  String? noneLabel,
  String Function(Set<T> selected)? doneLabel,
}) => showModalBottomSheet<Set<T>>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  builder: (context) => _OptionSheet<T>(
    title: title,
    subtitle: subtitle,
    groups: groups,
    selected: selected,
    multiple: multiple,
    noneLabel: noneLabel,
    doneLabel: doneLabel,
  ),
);

class _OptionSheet<T> extends StatefulWidget {
  const _OptionSheet({
    required this.title,
    required this.groups,
    required this.selected,
    required this.multiple,
    this.subtitle,
    this.noneLabel,
    this.doneLabel,
  });

  final String title;
  final String? subtitle;
  final List<SheetOptionGroup<T>> groups;
  final Set<T> selected;
  final bool multiple;
  final String? noneLabel;
  final String Function(Set<T> selected)? doneLabel;

  @override
  State<_OptionSheet<T>> createState() => _OptionSheetState<T>();
}

class _OptionSheetState<T> extends State<_OptionSheet<T>> {
  late final _selected = {...widget.selected};

  void _tap(T value) {
    if (!widget.multiple) {
      Navigator.of(context).pop({value});
      return;
    }
    setState(
      () => _selected.contains(value)
          ? _selected.remove(value)
          : _selected.add(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final noneLabel = widget.noneLabel;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AppText.detailTitle.copyWith(
                        color: c.tx,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  // Keeps the row as tall with and without the button.
                  Visibility.maintain(
                    visible: widget.multiple && _selected.isNotEmpty,
                    child: TextButton(
                      onPressed: () => setState(_selected.clear),
                      child: Text(l10n.libFilterClear),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.subtitle case final subtitle?)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  subtitle,
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
              ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 12),
                children: [
                  if (noneLabel != null && !widget.multiple)
                    _OptionRow(
                      label: noneLabel,
                      isSelected: _selected.isEmpty,
                      showsBox: false,
                      onTap: () => Navigator.of(context).pop(<T>{}),
                    ),
                  for (final group in widget.groups) ...[
                    if (group.title case final title?)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                        child: Text(
                          title.upperIn(context),
                          style: AppText.eyebrow.copyWith(color: c.mu),
                        ),
                      ),
                    for (final option in group.options)
                      _OptionRow(
                        label: option.label,
                        detail: option.detail,
                        count: option.count,
                        leading: option.leading,
                        isSelected: _selected.contains(option.value),
                        showsBox: widget.multiple,
                        onTap: () => _tap(option.value),
                      ),
                  ],
                ],
              ),
            ),
            if (widget.multiple)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(_selected),
                  child: Text(
                    widget.doneLabel?.call(_selected) ?? l10n.libDone,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.isSelected,
    required this.showsBox,
    required this.onTap,
    this.count,
    this.leading,
    this.detail,
  });

  final String label;
  final String? detail;
  final bool isSelected;

  /// Whether an option that is not chosen shows an empty tick box.
  final bool showsBox;
  final VoidCallback onTap;
  final int? count;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppText.bodyLg.copyWith(
                        color: c.tx,
                        fontWeight: isSelected ? FontWeight.w600 : null,
                      ),
                    ),
                    if (detail != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        detail!,
                        style: AppText.caption.copyWith(color: c.li),
                      ),
                    ],
                  ],
                ),
              ),
              if (count != null)
                Text('$count', style: AppText.caption.copyWith(color: c.li)),
              const SizedBox(width: 12),
              if (isSelected)
                Icon(Icons.check_circle_rounded, color: c.ac, size: 22)
              else if (showsBox)
                Icon(Icons.circle_outlined, color: c.bds, size: 22)
              else
                const SizedBox(width: 22),
            ],
          ),
        ),
      ),
    );
  }
}
