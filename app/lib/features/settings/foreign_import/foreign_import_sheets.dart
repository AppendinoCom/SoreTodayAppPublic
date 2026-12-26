import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/foreign_import_service.dart';
import '../../../domain/import/foreign_history.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'foreign_import_controller.dart';
import 'foreign_import_widgets.dart';

/// Lets the lifter pick an export of [format] and opens its preview; gives
/// back what was imported, or `null` when nothing was. With
/// [showsResult] off the preview leaves showing the result to the caller.
Future<ForeignImportResult?> openForeignImport(
  BuildContext context,
  WidgetRef ref,
  ForeignFormat format, {
  bool showsResult = true,
}) async {
  final controller = ref.read(foreignImportControllerProvider.notifier);
  final outcome = await controller.open(format);
  if (!context.mounted) return null;
  switch (outcome) {
    case ForeignOpened():
      return context.push<ForeignImportResult>(
        showsResult ? foreignImportRoute : '$foreignImportRoute?result=inline',
      );
    case ForeignCancelled():
      return null;
    case ForeignRejected(:final problem):
      final again = await _showRejected(context, format, problem);
      if (!again || !context.mounted) return null;
      return openForeignImport(context, ref, format, showsResult: showsResult);
  }
}

/// What is wrong with the file, said so the lifter can act on it.
String rejectionText(
  AppLocalizations l10n,
  ForeignFormat format,
  ForeignFileException? problem,
) {
  final app = format.label;
  final text = switch (problem?.problem) {
    null => l10n.extErrorUnreadable(app),
    ForeignFileProblem.empty => l10n.extErrorEmpty(app),
    ForeignFileProblem.noSets => l10n.extErrorNoSets(app),
    ForeignFileProblem.missingColumn => l10n.extErrorMissingColumn(
      app,
      problem!.column ?? '',
    ),
  };
  final other = problem?.looksLike;
  return other == null ? text : '$text ${l10n.extErrorLooksLike(other.label)}';
}

/// `true` when the lifter wants to choose another file.
Future<bool> _showRejected(
  BuildContext context,
  ForeignFormat format,
  ForeignFileException? problem,
) async {
  final again = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final c = context.c;
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            key: const ValueKey('ext_rejected'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.extErrorTitle,
                style: AppText.section.copyWith(color: c.tx),
              ),
              const SizedBox(height: 8),
              Text(
                rejectionText(l10n, format, problem),
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.extErrorAgain),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.extErrorClose),
              ),
            ],
          ),
        ),
      );
    },
  );
  return again ?? false;
}

/// What an import wrote.
Future<void> showForeignImportResult(
  BuildContext context,
  ForeignImportResult result,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => _ResultSheet(result: result),
);

class _ResultSheet extends StatelessWidget {
  const _ResultSheet({required this.result});

  final ForeignImportResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          key: const ValueKey('ext_result'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.grl,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check_rounded, color: c.gr, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.settingsDataImportDoneTitle,
                    style: AppText.section.copyWith(color: c.tx),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              l10n.extDoneBody(result.format.label),
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
            const SizedBox(height: 8),
            for (final (label, count) in [
              (l10n.extAdded, result.addedWorkouts),
              if (result.updatedWorkouts > 0)
                (l10n.extUpdated, result.updatedWorkouts),
              (l10n.settingsDataResultSets, result.setCount),
              (l10n.extNewExercises, result.createdExercises),
              (l10n.settingsDataResultNotes, result.noteCount),
            ])
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.divider)),
                ),
                child: StatRow(
                  label: label,
                  value: '$count',
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.settingsDataDone),
            ),
          ],
        ),
      ),
    );
  }
}
