import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/gym/equipment_catalogue.dart';
import '../../domain/gym/gym.dart';
import '../../domain/gym/weight_series.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/check_rows.dart';
import '../common/choices/choice_group.dart';
import '../common/choices/stepper_row.dart';
import '../common/choices/range_rows.dart';
import '../common/formatting.dart';
import '../common/stats/stats_widgets.dart';
import '../common/unit_text.dart';
import 'gym_weight_list_parts.dart';
import 'gym_weights_logic.dart';

/// Dumbbells or kettlebells: a range with odd weights besides it, or
/// every weight ticked one by one, with a field for a weight the usual
/// ones lack. Either way the list of weights is what is stored; switching
/// how it is shown never changes it. Kettlebells also say how many of
/// each weight there are (one unless set), so an exercise with a bell in
/// each hand only uses the weights there are two of.
class WeightListBody extends StatefulWidget {
  const WeightListBody({
    required this.kind,
    required this.weights,
    required this.unit,
    required this.onChanged,
    super.key,
  });

  final WeightKind kind;
  final GymWeights weights;
  final WeightUnit unit;
  final ValueChanged<GymWeights> onChanged;

  @override
  State<WeightListBody> createState() => _WeightListBodyState();
}

class _WeightListBodyState extends State<WeightListBody> {
  late var _mode = openingWeightListMode(widget.kind, _ticked);
  WeightSeries? _series;

  List<double> get _ticked => tickedWeights(widget.weights, widget.kind);

  List<double> get _choices => weightChoices(widget.kind, widget.unit);

  /// The series shown: the one being edited while it still writes out
  /// the stored list, else read anew from the list.
  WeightSeries _seriesNow() {
    final ticked = _ticked;
    final kept = _series;
    if (kept != null && sameWeights(kept.toList(), ticked)) return kept;
    return _series = seriesOf(ticked, _choices, widget.unit);
  }

  void _setSeries(WeightSeries series) {
    _series = series;
    widget.onChanged(listWith(widget.weights, widget.kind, series.toList()));
  }

  bool get _counts => widget.kind == WeightKind.kettlebells;

  /// The kettlebells in all for a preview of [weights] weights: the
  /// counts said for the gym's own weights on top.
  int _bells(int weights) {
    final total = kettlebellTotal(widget.weights);
    return total == null ? weights : weights + total - _ticked.length;
  }

  void _setCount(double kg, int count) =>
      widget.onChanged(withKettlebellCount(widget.weights, kg, count));

  Widget _countPill(AppLocalizations l10n, double kg) => WeightCountPill(
    key: Key('gym_weight_count_$kg'),
    keyName: 'gym_weight_count_$kg',
    count: widget.weights.kettlebellCount(kg),
    weightLabel: gymWeight(l10n, widget.unit, kg),
    onChanged: (count) => _setCount(kg, count),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unit = widget.unit;
    final canRange = _ticked.isNotEmpty;
    final mode = canRange ? _mode : WeightListMode.pickEach;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedPicker<WeightListMode>(
          key: const Key('gym_weights_mode'),
          values: WeightListMode.values,
          selected: mode,
          height: 36,
          labelOf: (mode) => switch (mode) {
            WeightListMode.range => l10n.gymWeightsRange,
            WeightListMode.pickEach => l10n.gymWeightsPickEach,
          },
          onChanged: (mode) => setState(() => _mode = mode),
        ),
        const SizedBox(height: 14),
        if (mode == WeightListMode.range)
          RangeRows(
            series: _seriesNow(),
            choices: _choices,
            steps: stepChoices(unit),
            unit: unit.shownIn(l10n.localeName),
            number: (kg) => formatNumber(unit.fromKg(kg), l10n.localeName),
            countLabel: (count) => widget.kind == WeightKind.kettlebells
                ? l10n.gymKettlebellCount(_bells(count))
                : l10n.gymDumbbellPairs(count),
            onChanged: _setSeries,
          )
        else ...[
          Text(
            l10n.gymWeightsPick,
            style: AppText.caption.copyWith(color: context.c.mu),
          ),
          const SizedBox(height: 10),
          CheckRows<double>(
            keyPrefix: 'gym_weight_${widget.kind.name}',
            values: pickEachValues(_choices, _ticked),
            isOn: (kg) => holdsWeight(_ticked, kg),
            labelOf: (kg) => gymWeight(l10n, unit, kg),
            trailingOf: _counts
                ? (kg) => holdsWeight(_ticked, kg) ? _countPill(l10n, kg) : null
                : null,
            onTap: (kg) => widget.onChanged(
              toggledWeight(widget.weights, widget.kind, kg),
            ),
          ),
          const SizedBox(height: 12),
          ChoiceGroup(
            children: [
              TypedWeightRow(
                keyName: 'gym_weight_typed',
                unit: unit,
                onAdd: (kg) => widget.onChanged(
                  withTypedWeight(widget.weights, widget.kind, kg),
                ),
              ),
            ],
          ),
        ],
        if (_counts && mode == WeightListMode.range && _ticked.isNotEmpty)
          ..._countSection(l10n),
      ],
    );
  }

  /// How many kettlebells of each weight, under a range.
  List<Widget> _countSection(AppLocalizations l10n) => [
    Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
      child: Semantics(
        header: true,
        child: Text(
          l10n.gymKettlebellHowMany,
          style: AppText.section.copyWith(color: context.c.tx),
        ),
      ),
    ),
    ChoiceGroup(
      children: [
        for (final kg in _ticked)
          StepperRow<int>(
            key: ValueKey('gym_weight_count_row_$kg'),
            label: gymWeight(l10n, widget.unit, kg),
            values: [for (var n = 1; n <= maxKettlebellCount; n++) n],
            value: widget.weights.kettlebellCount(kg),
            labelOf: l10n.gymWeightTimes,
            onChanged: (count) => _setCount(kg, count),
          ),
      ],
    ),
  ];
}
