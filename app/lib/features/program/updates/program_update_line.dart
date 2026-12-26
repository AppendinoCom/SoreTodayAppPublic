import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/program_updates.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../coaching/coaching.dart';
import 'program_update_actions.dart';

/// A line on the card of a program: the app has a newer version of it. A
/// tap shows what would change. Nothing without one, and while a coach
/// manages the plan.
class ProgramUpdateLine extends ConsumerWidget {
  const ProgramUpdateLine(
    this.programId, {
    this.padding = EdgeInsets.zero,
    this.hidesKept = false,
    super.key,
  });

  final String programId;
  final EdgeInsetsGeometry padding;

  /// Leaves out a version the lifter turned down.
  final bool hidesKept;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(programUpdatesProvider).value?[programId];
    final kept = ref.watch(keptVersionsProvider).value;
    if (entry == null || kept == null || watchPlanManager(ref) != null) {
      return const SizedBox.shrink();
    }
    if (hidesKept && kept.has(programId, entry.version)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return InkWell(
      key: ValueKey('program_update.$programId'),
      onTap: () => showProgramUpdate(context, ref, programId, entry),
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Icon(Icons.update_rounded, size: 20, color: c.acd),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.puAvailable,
                style: AppText.cardTitleSm.copyWith(
                  color: c.acd,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.li),
          ],
        ),
      ),
    );
  }
}
