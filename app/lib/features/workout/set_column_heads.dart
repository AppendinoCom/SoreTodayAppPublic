import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/model/slot.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/effort_text.dart';
import '../common/sentence_case.dart';
import '../common/shrink_text.dart';
import '../common/unit_text.dart';
import 'last_time_column.dart';
import 'set_fields.dart';
import 'workout_text.dart';

/// The heads of the set columns. An exercise logged by distance has a
/// time and a distance column; the effort column is named by the lifter's
/// effort scale.
class SetColumnHeads extends ConsumerWidget {
  const SetColumnHeads({
    required this.inputMode,
    required this.unit,
    this.hasRirColumn = true,
    this.isBodyweight = false,
    super.key,
  });

  final SetInputMode inputMode;
  final WeightUnit unit;

  /// Whether any set of the exercise asks for RIR.
  final bool hasRirColumn;

  /// A bodyweight exercise: its weight column is added weight (`+KG`).
  final bool isBodyweight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final style = AppText.eyebrow.copyWith(color: context.c.li);
    final effort = effortName(l10n, ref.watch(effortScaleProvider));
    final countName = inputMode == SetInputMode.distance
        ? ref.watch(distanceUnitProvider).shownIn(l10n.localeName)
        : l10n.columnReps;
    Widget head(String label, double width) => SizedBox(
      width: width,
      child: ShrinkText(
        label.upperIn(context),
        alignment: Alignment.center,
        style: style,
      ),
    );
    const gap = SizedBox(width: SetColumns.gap);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          const SizedBox(width: SetColumns.tag),
          gap,
          for (final label
              // A distance row keeps both under each other.
              in inputMode != SetInputMode.distance &&
                      hasLastTimeColumn(context)
                  ? [l10n.columnTarget, l10n.columnLastTime]
                  : [l10n.columnPlan])
            Expanded(
              // Shrinks a little in a narrow card instead of being cut off.
              child: ShrinkText(label.upperIn(context), style: style),
            ),
          gap,
          head(
            weightColumnName(l10n, inputMode, unit, isBodyweight: isBodyweight),
            SetColumns.weightFor(hasRir: hasRirColumn),
          ),
          if (inputMode != SetInputMode.time) ...[
            gap,
            head(countName, SetColumns.countFor(hasRir: hasRirColumn)),
          ],
          if (hasRirColumn) ...[gap, head(effort, SetColumns.rir)],
          gap,
          const SizedBox(width: SetColumns.check),
        ],
      ),
    );
  }
}
