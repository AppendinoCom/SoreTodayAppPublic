import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/routine_folder_providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/choices/choice_group.dart';
import '../common/choices/value_row.dart';
import '../common/option_sheet.dart';

/// Which workout a lifting session the lifter plans starts as: a free
/// workout (`null`), a Smart workout made on the day, or one of their
/// routines, named [routineName].
class LiftingRow extends ConsumerWidget {
  const LiftingRow({
    required this.plan,
    required this.routineName,
    required this.onChanged,
    super.key,
  });

  final StrengthPlan? plan;
  final String? routineName;
  final void Function(StrengthPlan? plan, String? routineName) onChanged;

  static const _free = '';
  static const _smart = '@smart';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final routines = ref.watch(routinesProvider).value ?? const [];
    final folders = ref.watch(routineFolderNamesProvider);
    final current = switch (plan?.source) {
      StrengthSource.smart => _smart,
      StrengthSource.routine => plan?.routineId ?? _free,
      _ => _free,
    };
    final names = {
      _free: l10n.paLiftingFree,
      _smart: l10n.paLiftingSmart,
      for (final r in routines) r.routine.id: l10n.routineName(r.routine.name),
    };
    return ChoiceGroup(
      children: [
        ValueRow(
          key: const ValueKey('act_lifting'),
          label: l10n.paLifting,
          value:
              names[current] ??
              l10n.routineName(routineName ?? l10n.paLiftingFree),
          onTap: () async {
            final picked = await showOptionSheet<String>(
              context,
              title: l10n.paLiftingTitle,
              selected: {current},
              groups: [
                SheetOptionGroup([
                  SheetOption(_free, l10n.paLiftingFree),
                  SheetOption(_smart, l10n.paLiftingSmart),
                ]),
                if (routines.isNotEmpty)
                  SheetOptionGroup(title: l10n.paLiftingRoutines, [
                    for (final r in routines)
                      SheetOption(
                        r.routine.id,
                        l10n.routineName(r.routine.name),
                        detail: folders[r.routine.id],
                      ),
                  ]),
              ],
            );
            final id = picked?.firstOrNull;
            if (id == null) return;
            onChanged(switch (id) {
              _free => null,
              _smart => const StrengthPlan(source: StrengthSource.smart),
              _ => StrengthPlan(source: StrengthSource.routine, routineId: id),
            }, id == _free || id == _smart ? null : names[id]);
          },
        ),
      ],
    );
  }
}
