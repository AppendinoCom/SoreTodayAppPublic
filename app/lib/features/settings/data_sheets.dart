import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/sentence_case.dart';
import 'data_controller.dart';

/// Asks the lifter to type a word before something is deleted for good.
/// `true` only when they did and pressed the button.
Future<bool> confirmDeletion(
  BuildContext context, {
  required String title,
  required String body,
}) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _ConfirmDeletionSheet(title: title, body: body),
  );
  return confirmed ?? false;
}

class _ConfirmDeletionSheet extends StatefulWidget {
  const _ConfirmDeletionSheet({required this.title, required this.body});

  final String title;
  final String body;

  @override
  State<_ConfirmDeletionSheet> createState() => _ConfirmDeletionSheetState();
}

class _ConfirmDeletionSheetState extends State<_ConfirmDeletionSheet> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final word = l10n.settingsDataConfirmWord;
    final isTyped = l10n.upper(_typed.text.trim()) == l10n.upper(word);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: AppText.section.copyWith(color: c.tx)),
            const SizedBox(height: 8),
            Text(widget.body, style: AppText.bodySm.copyWith(color: c.mu)),
            const SizedBox(height: 18),
            TextField(
              key: const ValueKey('confirm_word'),
              controller: _typed,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: l10n.settingsDataConfirmPrompt(word),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: isTyped ? () => Navigator.of(context).pop(true) : null,
              style: FilledButton.styleFrom(
                backgroundColor: c.rd,
                foregroundColor: c.onAccent,
              ),
              child: Text(l10n.settingsDataConfirmDelete),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.settingsDataConfirmCancel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tells the lifter what an import brought in, with the importer's
/// remarks when it had any.
Future<void> showImportResult(BuildContext context, ImportOutcome outcome) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _ImportResultSheet(outcome: outcome),
    );

class _ImportResultSheet extends StatelessWidget {
  const _ImportResultSheet({required this.outcome});

  final ImportOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final (body, counts, warnings) = _content(l10n);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _ResultTitle(),
              const SizedBox(height: 10),
              Text(body, style: AppText.bodySm.copyWith(color: c.mu)),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (label, count) in counts)
                        _CountRow(label: label, count: count),
                      if (warnings.isNotEmpty) _Warnings(warnings: warnings),
                    ],
                  ),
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
      ),
    );
  }

  /// The sentence under the title, the counts and the importer's remarks.
  (String, List<(String, int)>, List<String>) _content(AppLocalizations l10n) =>
      switch (outcome) {
        BackupImported(:final summary) => (
          l10n.settingsDataImportBackupBody,
          [
            (l10n.settingsDataResultPrograms, summary.programCount),
            // Most backups have neither; a row of zeros says nothing.
            if (summary.routineCount > 0)
              (l10n.settingsDataResultRoutines, summary.routineCount),
            if (summary.gymCount > 0)
              (l10n.settingsDataResultGyms, summary.gymCount),
            (l10n.settingsDataResultExercises, summary.exerciseCount),
            (l10n.settingsDataResultWorkouts, summary.workoutCount),
            (l10n.settingsDataResultSets, summary.setCount),
            (l10n.settingsDataResultNotes, summary.noteCount),
            (l10n.settingsDataResultSettings, summary.settingCount),
          ],
          const <String>[],
        ),
        LegacyImported(:final summary, :final settingCount) => (
          l10n.settingsDataImportLegacyBody(summary.programName),
          [
            (l10n.settingsDataResultWorkouts, summary.workoutCount),
            (l10n.settingsDataResultSets, summary.setCount),
            (l10n.settingsDataResultNotes, summary.noteCount),
            (l10n.settingsDataResultSettings, settingCount),
          ],
          summary.warnings,
        ),
        ImportFailed() => ('', const [], const <String>[]),
      };
}

/// A green tick and "Import finished".
class _ResultTitle extends StatelessWidget {
  const _ResultTitle();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: c.grl, shape: BoxShape.circle),
          child: Icon(Icons.check_rounded, color: c.gr, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppLocalizations.of(context).settingsDataImportDoneTitle,
            style: AppText.section.copyWith(color: c.tx),
          ),
        ),
      ],
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppText.bodyLg.copyWith(color: c.tx)),
          ),
          Text('$count', style: AppText.counter.copyWith(color: c.tx)),
        ],
      ),
    );
  }
}

class _Warnings extends StatelessWidget {
  const _Warnings({required this.warnings});

  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.aml,
        borderRadius: BorderRadius.circular(AppRadii.option),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: c.am),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.settingsDataWarnings(warnings.length),
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
          for (final warning in warnings)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                warning,
                style: AppText.caption.copyWith(color: c.tx),
              ),
            ),
        ],
      ),
    );
  }
}
