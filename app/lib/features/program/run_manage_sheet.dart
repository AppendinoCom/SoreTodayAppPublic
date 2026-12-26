import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/run/run_rules.dart';
import '../../l10n/generated/app_localizations.dart';
import 'plan_text.dart';
import 'run_actions.dart';
import 'run_state.dart';
import 'run_widgets.dart';

/// What the lifter can do with the run as a whole: pause it, begin the
/// next cycle, start this one over, pick another program.
///
/// [context] and [ref] are those of the page underneath; an action closes
/// the sheet and goes on from the page.
Future<void> showRunManageSheet(
  BuildContext context,
  WidgetRef ref,
  RunState state,
) {
  final l10n = AppLocalizations.of(context);
  final c = context.c;
  final run = state.run;
  final unit = planUnitOf(run.program);
  final restart = CycleRestart.of(state.progress);
  final controller = ref.read(runControllerProvider);

  void act(BuildContext sheet, void Function() action) {
    Navigator.of(sheet).pop();
    action();
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                l10n.manageProgram,
                style: AppText.section.copyWith(color: c.tx),
              ),
            ),
            if (run.isPaused)
              _ActionRow(
                icon: Icons.play_arrow_rounded,
                title: run.startsOn == null
                    ? l10n.resumeProgram
                    : l10n.startProgramNow,
                subtitle: run.startsOn == null
                    ? l10n.resumeProgramHint
                    : l10n.startProgramNowHint,
                onTap: () => act(sheet, () => controller.resume(state)),
              )
            else
              _ActionRow(
                icon: Icons.pause_rounded,
                title: l10n.pauseProgram,
                subtitle: l10n.pauseProgramHint,
                onTap: () => act(sheet, () => controller.pause(state)),
              ),
            _ActionRow(
              icon: Icons.skip_next_rounded,
              title: l10n.startCycle(unit, run.cycle + 1),
              subtitle: l10n.startCycleHint(unit),
              onTap: () =>
                  act(sheet, () => confirmNextCycle(context, ref, state)),
            ),
            _ActionRow(
              icon: Icons.restart_alt_rounded,
              title: l10n.restartCycle(unit, run.cycle),
              subtitle: restart.losesData
                  ? l10n.restartCycleHint(unit, restart.workoutCount)
                  : l10n.restartCycleNothing(unit),
              color: c.rd,
              tint: c.rdl,
              onTap: restart.losesData
                  ? () => act(
                      sheet,
                      () => confirmRestartCycle(context, ref, state),
                    )
                  : null,
            ),
            _ActionRow(
              icon: Icons.folder_copy_outlined,
              title: l10n.programLibrary,
              subtitle: l10n.programLibraryHint,
              onTap: () => act(sheet, () => context.push(programLibraryRoute)),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
    this.tint,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// `null` greys the row out.
  final VoidCallback? onTap;
  final Color? color;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
          child: Row(
            children: [
              IconTile(icon, color: color, tint: tint),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.cardTitleSm.copyWith(
                        color: color ?? c.tx,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
