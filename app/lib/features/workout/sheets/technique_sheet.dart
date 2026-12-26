import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/program.dart';
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/effort_text.dart';
import '../set_fields.dart';
import '../workout_text.dart';
import '../workout_widgets.dart';

/// What a named technique is and what its sets ask for.
Future<void> showTechniqueSheet(
  BuildContext context, {
  required Technique technique,
  required ExerciseSheet sheet,
}) => showAppSheet<void>(
  context,
  (context) => _TechniqueSheet(technique: technique, sheet: sheet),
);

class _TechniqueSheet extends ConsumerWidget {
  const _TechniqueSheet({required this.technique, required this.sheet});

  final Technique technique;
  final ExerciseSheet sheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final lines = [
      for (final line in sheet.lines)
        if (line.isExtension && line.planned != null) line,
    ];
    return SheetFrame(
      title: l10n.plan(technique.name),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (technique.description != null)
              Text(
                l10n.plan(technique.description!),
                style: AppText.bodyLg.copyWith(color: c.tx),
              ),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SetTag(
                      label: setLabel(
                        line.type,
                        line.index,
                        ofType: lines.where((l) => l.type == line.type).length,
                      ),
                      color: setTypeColor(context, line.type),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          [
                            targetLabel(
                              l10n,
                              line.planned!,
                              scale: ref.watch(effortScaleProvider),
                            ),
                            setDetails(l10n, line.planned!),
                          ].where((part) => part.isNotEmpty).join(' · '),
                          style: AppText.bodySm.copyWith(color: c.mu),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
