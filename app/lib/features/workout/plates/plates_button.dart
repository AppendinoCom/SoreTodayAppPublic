import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/workout_sheet/sheet_tips.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../set_row_slots.dart';
import '../tips/tip_providers.dart';
import 'bar_drawing.dart';
import 'plates_sheet.dart';

/// The button of a set row that opens the plates calculator for the row's
/// weight: what the lifter typed, else what the tip suggests, else what
/// the row would log. Not there for an exercise that is not loaded with
/// plates, and while the row has no weight to load.
class PlatesButton extends ConsumerWidget {
  const PlatesButton({required this.row, super.key});

  final SetRowContext row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final exercise = row.exercise;
    final bar = barOf(row.sheet, exercise, prefs);
    final workoutId = row.workoutId;
    if (bar == null || exercise == null || workoutId == null) {
      return const SizedBox.shrink();
    }
    final tips = ref.watch(
      sheetTipsProvider((workoutId: workoutId, sheetKey: row.sheet.key)),
    );
    final weight =
        row.enteredWeight ?? tipOfLine(tips, row.line)?.weight ?? row.weight;
    if (weight == null || weight <= 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final fill = row.fill;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Tooltip(
        message: l10n.plateButton,
        child: Material(
          color: c.seg,
          borderRadius: BorderRadius.circular(AppRadii.field),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => showPlatesSheet(
              context,
              exerciseName: exercise.name,
              bar: bar,
              weight: weight,
              onUse: fill == null
                  ? null
                  : (kilograms) => fill(SetFill(weight: kilograms)),
            ),
            child: SizedBox(
              width: 38,
              height: 28,
              child: Center(child: PlatesGlyph(color: c.tx)),
            ),
          ),
        ),
      ),
    );
  }
}
