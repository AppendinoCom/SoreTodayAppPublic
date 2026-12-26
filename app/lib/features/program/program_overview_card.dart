import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../common/formatting.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import 'about_program.dart';
import 'plan_text.dart';
import 'run_state.dart';
import 'run_text.dart';
import 'run_widgets.dart';

/// The program the lifter follows: its name, what it is about and how far
/// the cycle is.
class ProgramOverviewCard extends StatelessWidget {
  const ProgramOverviewCard({required this.state, super.key});

  final RunState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final run = state.run;
    final program = run.program;
    final total = state.progress.trainingDays.length;
    final done = state.progress.completedCount;
    final summary = l10n.plan(program.shortDescription?.trim() ?? '');
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.plan(program.name),
            style: AppText.section.copyWith(color: c.tx),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final text in runTexts(l10n, state))
                TagPill(text, color: c.acd, tint: c.acl),
              if (program.version != null)
                TagPill(l10n.programVersion(program.version!)),
              if (run.isPaused)
                TagPill(
                  run.startsOn == null
                      ? l10n.programPaused
                      : l10n.programStartsOn(
                          formatDay(run.startsOn!, l10n.localeName),
                        ),
                  icon: Icons.pause_rounded,
                  color: c.am,
                  tint: c.aml,
                ),
            ],
          ),
          if (summary.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(summary, style: AppText.bodySm.copyWith(color: c.mu)),
          ],
          if (hasAboutText(program))
            AboutProgramButton(program, label: l10n.aboutProgram)
          else
            const SizedBox(height: 14),
          Divider(color: c.divider),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: Eyebrow(l10n.cycleProgress(planUnitOf(program)))),
              Text(
                l10n.workoutsOf(done, total),
                style: AppText.counter.copyWith(color: c.mu),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ProgressBar(total == 0 ? 0 : done / total),
        ],
      ),
    );
  }
}
