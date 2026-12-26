import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/library/muscles.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/option_sheet.dart';

/// What can be done with one exercise of the proposal.
enum PickAction { replace, sets, up, down, less, never, remove }

/// Asks what to do with an exercise. [canMoveUp] and [canMoveDown] say
/// whether it has a neighbour that way.
Future<PickAction?> showPickActions(
  BuildContext context, {
  required String name,
  required bool canMoveUp,
  required bool canMoveDown,
}) async {
  final l10n = AppLocalizations.of(context);
  final c = context.c;
  Widget icon(IconData data, [Color? color]) =>
      Icon(data, size: 20, color: color ?? c.mu);
  final chosen = await showOptionSheet<PickAction>(
    context,
    title: name,
    groups: [
      SheetOptionGroup([
        SheetOption(
          PickAction.replace,
          l10n.genReplace,
          leading: icon(Icons.swap_horiz_rounded),
        ),
        SheetOption(
          PickAction.sets,
          l10n.smartActionSets,
          leading: icon(Icons.tune_rounded),
        ),
        if (canMoveUp)
          SheetOption(
            PickAction.up,
            l10n.smartActionUp,
            leading: icon(Icons.arrow_upward_rounded),
          ),
        if (canMoveDown)
          SheetOption(
            PickAction.down,
            l10n.smartActionDown,
            leading: icon(Icons.arrow_downward_rounded),
          ),
      ]),
      SheetOptionGroup([
        SheetOption(
          PickAction.less,
          l10n.smartActionLess,
          leading: icon(Icons.trending_down_rounded),
        ),
        SheetOption(
          PickAction.never,
          l10n.smartActionNever,
          leading: icon(Icons.block_rounded, c.am),
        ),
        SheetOption(
          PickAction.remove,
          l10n.genRemove,
          leading: icon(Icons.close_rounded),
        ),
      ]),
    ],
  );
  return chosen?.firstOrNull;
}

/// Asks how many working sets an exercise gets.
Future<int?> showSetsSheet(BuildContext context, int current) async {
  final l10n = AppLocalizations.of(context);
  final chosen = await showOptionSheet<int>(
    context,
    title: l10n.smartSetsTitle,
    selected: {current},
    groups: [
      SheetOptionGroup([
        for (var count = 1; count <= 6; count++)
          SheetOption(count, l10n.genSets(count)),
      ]),
    ],
  );
  return chosen?.firstOrNull;
}

/// The muscles a session can be built from, head to toe.
const pickableMuscles = [
  Muscle.chest,
  Muscle.lats,
  Muscle.midBack,
  Muscle.traps,
  Muscle.shoulders,
  Muscle.sideDelts,
  Muscle.rearDelts,
  Muscle.biceps,
  Muscle.triceps,
  Muscle.forearms,
  Muscle.abs,
  Muscle.lowerBack,
  Muscle.glutes,
  Muscle.quads,
  Muscle.hamstrings,
  Muscle.calves,
];
