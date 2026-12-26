import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../common/option_sheet.dart';
import '../common/stats/stats_widgets.dart';

/// One value out of [values], without chips (docs ux-mockups §5): a
/// segmented picker when the values are few and short, else a value row
/// showing the current value that opens a sheet titled [title].
class CardioChoice<T> extends StatelessWidget {
  const CardioChoice({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.iconOf,
    super.key,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final IconData? Function(T value)? iconOf;
  final ValueChanged<T> onChanged;

  /// Most segments, and the longest label, that fit side by side.
  static const _maxSegments = 6;
  static const _maxLabel = 6;

  bool get _segmented =>
      values.length <= _maxSegments &&
      values.every((v) => labelOf(v).length <= _maxLabel);

  @override
  Widget build(BuildContext context) {
    if (_segmented) {
      return SegmentedPicker<T>(
        values: values,
        selected: selected,
        labelOf: labelOf,
        onChanged: onChanged,
      );
    }
    final c = context.c;
    final icon = iconOf?.call(selected);
    return Material(
      color: c.seg,
      borderRadius: BorderRadius.circular(AppRadii.field),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.field),
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: c.ac),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  labelOf(selected),
                  style: AppText.bodySm.copyWith(
                    color: c.tx,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.li),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final picked = await showOptionSheet<int>(
      context,
      title: title,
      selected: {values.indexOf(selected)},
      groups: [
        SheetOptionGroup([
          for (final (i, value) in values.indexed)
            SheetOption(
              i,
              labelOf(value),
              leading: switch (iconOf?.call(value)) {
                final icon? => Icon(icon),
                null => null,
              },
            ),
        ]),
      ],
    );
    if (picked == null || picked.isEmpty) return;
    onChanged(values[picked.first]);
  }
}
