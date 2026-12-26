import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/program.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import 'run_widgets.dart';

/// Whether there is more to read about [program] than its summary.
bool hasAboutText(Program program) =>
    (program.description?.trim().isNotEmpty ?? false) ||
    program.techniques.isNotEmpty;

/// Opens what a program or a folder of routines says about itself; nothing
/// when it says nothing.
class AboutProgramButton extends StatelessWidget {
  const AboutProgramButton(this.program, {required this.label, super.key});

  final Program program;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (!hasAboutText(program)) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: () => showAboutProgram(context, program),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(label),
      ),
    );
  }
}

/// The program's full description and its intensity techniques.
void showAboutProgram(BuildContext context, Program program) {
  final l10n = AppLocalizations.of(context);
  final c = context.c;
  final description = l10n.plan(program.description?.trim() ?? '');
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          Text(
            l10n.plan(program.name),
            style: AppText.detailTitle.copyWith(color: c.tx),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            ProgramText(
              description,
              style: AppText.bodyLg.copyWith(color: c.mu),
            ),
          ],
          if (program.techniques.isNotEmpty) ...[
            const SizedBox(height: 24),
            Eyebrow(l10n.intensityTechniques, color: c.pu),
            for (final technique in program.techniques) ...[
              const SizedBox(height: 14),
              Text(
                l10n.plan(technique.name),
                style: AppText.cardTitle.copyWith(color: c.tx),
              ),
              if (technique.description != null) ...[
                const SizedBox(height: 4),
                ProgramText(
                  l10n.plan(technique.description!),
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
              ],
            ],
          ],
        ],
      ),
    ),
  );
}
