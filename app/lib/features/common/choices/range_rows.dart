import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/gym/weight_series.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../option_sheet.dart';
import 'choice_group.dart';
import 'value_row.dart';

/// A regular series of values with exceptions, as rows: lightest,
/// heaviest and step, a preview of every value, and the odd values on
/// their own ("Also has", with a way to add one and to remove each).
class RangeRows extends StatelessWidget {
  const RangeRows({
    required this.series,
    required this.choices,
    required this.steps,
    required this.number,
    required this.unit,
    required this.countLabel,
    required this.onChanged,
    super.key,
  });

  final WeightSeries series;

  /// The values the lightest, the heaviest and an extra are picked from.
  final List<double> choices;

  /// The steps to pick from.
  final List<double> steps;

  /// A value without its unit (`12.5`).
  final String Function(double value) number;

  /// The unit after a value (`kg`).
  final String unit;

  /// What the preview counts (`20 pairs`).
  final String Function(int count) countLabel;
  final ValueChanged<WeightSeries> onChanged;

  /// Every value in a line, the middle left out of a long one:
  /// `2, 4, 6, 8, 10, 12, 14 … 36, 38, 40 kg`.
  static String preview(List<String> values, String unit) {
    final shown = values.length <= 10
        ? values.join(', ')
        : '${values.take(7).join(', ')} … '
              '${values.skip(values.length - 3).join(', ')}';
    return values.isEmpty ? '' : '$shown $unit';
  }

  String _withUnit(double value) => '${number(value)} $unit';

  bool _inRange(double value) =>
      series.regular.any((w) => (w - value).abs() < WeightSeries.tolerance);

  Future<void> _pick(
    BuildContext context, {
    required String title,
    required List<double> options,
    required double selected,
    required WeightSeries Function(double value) apply,
  }) async {
    final picked = await pickOne<double>(
      context,
      title: title,
      selected: selected,
      options: [for (final v in options) SheetOption(v, _withUnit(v))],
    );
    if (picked != null) onChanged(apply(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final all = series.toList();
    final highs = series.heaviestChoices(
      choices.fold(series.lightest, (a, b) => b > a ? b : a),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceGroup(
          children: [
            ValueRow(
              key: const Key('range_lightest'),
              label: l10n.choiceRangeLightest,
              value: _withUnit(series.lightest),
              onTap: () => _pick(
                context,
                title: l10n.choiceRangeLightest,
                options: choices,
                selected: series.lightest,
                apply: (v) => series.copyWith(lightest: v),
              ),
            ),
            ValueRow(
              key: const Key('range_heaviest'),
              label: l10n.choiceRangeHeaviest,
              value: _withUnit(series.heaviest),
              onTap: () => _pick(
                context,
                title: l10n.choiceRangeHeaviest,
                options: highs,
                selected: series.heaviest,
                apply: (v) => series.copyWith(heaviest: v),
              ),
            ),
            ValueRow(
              key: const Key('range_step'),
              label: l10n.choiceRangeStep,
              value: _withUnit(series.step),
              onTap: () => _pick(
                context,
                title: l10n.choiceRangeStep,
                options: steps,
                selected: series.step,
                apply: (v) => series.copyWith(step: v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Preview(
          count: countLabel(all.length),
          values: preview([for (final v in all) number(v)], unit),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
          child: Semantics(
            header: true,
            child: Text(
              l10n.choiceRangeAlsoHas,
              style: AppText.section.copyWith(color: c.tx),
            ),
          ),
        ),
        ChoiceGroup(
          children: [
            for (final extra in series.extras)
              if (!_inRange(extra))
                _ExtraRow(
                  key: Key('range_extra_$extra'),
                  label: _withUnit(extra),
                  onRemove: () => onChanged(
                    series.copyWith(extras: [...series.extras]..remove(extra)),
                  ),
                ),
            _AddRow(onTap: () => _add(context, all)),
          ],
        ),
      ],
    );
  }

  Future<void> _add(BuildContext context, List<double> all) async {
    final l10n = AppLocalizations.of(context);
    final free = [
      for (final v in choices)
        if (!all.any((w) => (w - v).abs() < WeightSeries.tolerance)) v,
    ];
    final picked = await showOptionSheet<double>(
      context,
      title: l10n.choiceRangeAdd,
      groups: [
        SheetOptionGroup([for (final v in free) SheetOption(v, _withUnit(v))]),
      ],
    );
    final value = picked?.firstOrNull;
    if (value == null) return;
    onChanged(series.copyWith(extras: [...series.extras, value]..sort()));
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.count, required this.values});

  final String count;
  final String values;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      key: const Key('range_preview'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.bd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(count, style: AppText.secondary.copyWith(color: c.mu)),
          const SizedBox(height: 4),
          Text(values, style: AppText.bodyLg.copyWith(color: c.tx)),
        ],
      ),
    );
  }
}

class _ExtraRow extends StatelessWidget {
  const _ExtraRow({required this.label, required this.onRemove, super.key});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppText.bodyLg.copyWith(color: c.tx)),
          ),
          IconButton(
            tooltip: l10n.choiceRangeRemove(label),
            onPressed: onRemove,
            icon: Icon(Icons.remove_circle_outline_rounded, color: c.mu),
          ),
        ],
      ),
    );
  }
}

class _AddRow extends StatelessWidget {
  const _AddRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return InkWell(
      key: const Key('range_add'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            Icon(Icons.add_rounded, color: c.acd),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.choiceRangeAdd,
                style: AppText.bodyLg.copyWith(
                  color: c.acd,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
