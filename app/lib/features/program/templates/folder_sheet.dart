import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/built_in_programs.dart';
import '../../../data/providers.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../domain/model/program.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../about_program.dart';
import '../editor/editor_parts.dart';
import 'day_preview.dart';
import 'template_sheet.dart';

/// What the lifter wants of a folder of routines.
sealed class FolderChoice {
  const FolderChoice(this.source);

  /// The folder, as it was read for the sheet.
  final Program source;
}

final class WholeFolder extends FolderChoice {
  const WholeFolder(super.source);
}

final class OneRoutine extends FolderChoice {
  const OneRoutine(super.source, this.dayId);

  final String dayId;
}

/// A folder of routines of the catalogue: each routine with its exercises
/// and a button to add it alone, and the button that adds them all. Pops
/// with what the lifter chose.
class FolderSheet extends ConsumerWidget {
  const FolderSheet({required this.offer, required this.isOwned, super.key});

  final BuiltInOffer offer;

  /// Whether the lifter has a routine of it left: adding makes a copy.
  final bool isOwned;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final folder = ref.watch(builtInProgramProvider(offer.entry.asset));
    final catalogue = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final source = folder.value;
    final note = isOwned ? l10n.ppFolderOwned : null;
    void choose(FolderChoice choice) => Navigator.of(context).pop(choice);
    return SheetForm(
      title: l10n.plan(offer.name),
      subtitle: l10n.plan(offer.summary),
      footer: source == null
          ? null
          : AddCopyFooter(
              note: note,
              label: isOwned
                  ? l10n.ppAddCopy
                  : l10n.ppAddFolder(source.days.length),
              onAdd: () => choose(WholeFolder(source)),
            ),
      children: [
        OfferFactsLine(offer),
        if (source != null)
          AboutProgramButton(source, label: l10n.aboutRoutines),
        CopyNote(note),
        ...folder.when(
          loading: () => const [
            Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          error: (error, stackTrace) => [Text(l10n.ppFolderLoadFailed)],
          data: (source) => [
            for (final day in source.days)
              DayPreview(
                day: day,
                exercises: {
                  ...catalogue,
                  for (final exercise in source.exercises)
                    exercise.id: exercise,
                },
                action: Semantics(
                  button: true,
                  label: l10n.ppAddRoutine(l10n.plan(day.name)),
                  onTap: () => choose(OneRoutine(source, day.id)),
                  excludeSemantics: true,
                  child: TextButton(
                    key: ValueKey('folder_add_${day.id}'),
                    onPressed: () => choose(OneRoutine(source, day.id)),
                    // Its text ends where the exercises do.
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(left: 12),
                      alignment: Alignment.centerRight,
                    ),
                    child: Text(l10n.editAdd),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
