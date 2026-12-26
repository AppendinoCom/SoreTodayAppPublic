import 'package:material_ui/material_ui.dart';

import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_shape.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/choice_group.dart';
import '../common/choices/stepper_row.dart';
import '../common/choices/value_row.dart';
import '../common/option_sheet.dart';
import 'cardio_labels.dart';

/// One kind of cardio as a group of rows: a switch, and while it is on,
/// its length and its preferred activity (Any, or one of [activities]).
class CardioShapeRows extends StatelessWidget {
  const CardioShapeRows({
    required this.keyName,
    required this.title,
    required this.hint,
    required this.shape,
    required this.lengths,
    required this.activities,
    required this.onChanged,
    super.key,
  });

  /// Prefix of the rows' keys (`cs_after`, `cs_standalone`).
  final String keyName;
  final String title;
  final String hint;
  final CardioShape shape;

  /// The lengths offered, in minutes.
  final List<int> lengths;

  /// What the lifter does at their gyms.
  final List<CardioModality> activities;
  final ValueChanged<CardioShape> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activity = shape.activity;
    return ChoiceGroup(
      children: [
        ChoiceSwitchRow(
          key: ValueKey('${keyName}_on'),
          title: title,
          hint: hint,
          value: shape.on,
          onChanged: (on) => onChanged(shape.copyWith(on: on)),
        ),
        if (shape.on) ...[
          StepperRow<int>(
            key: ValueKey('${keyName}_minutes'),
            label: l10n.cardioShapeLength,
            values: [
              ...lengths,
              if (!lengths.contains(shape.minutes)) shape.minutes,
            ]..sort(),
            value: shape.minutes,
            labelOf: l10n.cardioMinutes,
            onChanged: (m) => onChanged(shape.copyWith(minutes: m)),
          ),
          ValueRow(
            key: ValueKey('${keyName}_activity'),
            label: l10n.cardioShapeActivity,
            value: activity == null
                ? l10n.cardioFavouriteAny
                : modalityLabel(l10n, activity),
            isPlaceholder: activity == null,
            onTap: () => _pick(context, l10n),
          ),
        ],
      ],
    );
  }

  Future<void> _pick(BuildContext context, AppLocalizations l10n) async {
    final values = <CardioModality?>[null, ...activities];
    final picked = await showOptionSheet<int>(
      context,
      title: l10n.cardioShapeActivity,
      selected: {values.indexOf(shape.activity).clamp(0, values.length)},
      groups: [
        SheetOptionGroup([
          for (final (i, m) in values.indexed)
            SheetOption(
              i,
              m == null ? l10n.cardioFavouriteAny : modalityLabel(l10n, m),
            ),
        ]),
      ],
    );
    if (picked == null || picked.isEmpty) return;
    onChanged(shape.copyWith(activity: () => values[picked.first]));
  }
}

/// The lengths offered for a block after lifting, in minutes.
List<int> get afterLiftingLengths => [
  for (var m = afterLiftingRange.min; m <= afterLiftingRange.max; m += 5) m,
];

/// The lengths offered for a session of its own, in minutes.
List<int> get standaloneLengths => [
  for (var m = standaloneRange.min; m <= 60; m += 5) m,
  75,
  90,
  120,
];

/// The weekly targets offered, in minutes: none, then 10-minute steps.
List<int> get weeklyTargets => [
  for (var m = weeklyRange.min; m <= weeklyRange.max; m += weeklyStep) m,
];
