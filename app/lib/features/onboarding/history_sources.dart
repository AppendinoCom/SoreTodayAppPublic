import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/onboarding_providers.dart';
import '../../domain/import/foreign_history.dart';
import '../../domain/onboarding/onboarding_profile.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import '../settings/foreign_import/foreign_import_sheets.dart';
import 'onboarding_widgets.dart';

/// The apps a lifter's history can come from.
enum HistoryApp {
  hevy,
  strong,
  fitNotes,
  fitbod,
  soreToday,

  /// This app's own CSV export, e.g. from another phone.
  soreTodayCsv,
}

/// What an import brought, in the words of its summary.
class ImportedHistory {
  const ImportedHistory({
    required this.app,
    required this.workouts,
    this.exercises,
    this.sets,
  });

  final String app;
  final int workouts;
  final int? exercises;
  final int? sets;
}

/// Every app to bring history from, with equal weight, and starting
/// fresh. Tapping an app says how to get its export out and offers to
/// pick the file; once imported, the summary takes the list's place and
/// [doneAction] follows it.
class HistorySources extends ConsumerStatefulWidget {
  const HistorySources({
    required this.doneAction,
    this.onFresh,
    this.showsResultSheet = false,
    super.key,
  });

  /// Sums up an import from another app in the preview's own
  /// sheet and then leaves this screen, instead of showing it in place.
  final bool showsResultSheet;

  /// "I'm starting fresh"; left out where only importing makes sense.
  final VoidCallback? onFresh;
  final Widget doneAction;

  @override
  ConsumerState<HistorySources> createState() => _HistorySourcesState();
}

class _HistorySourcesState extends ConsumerState<HistorySources> {
  HistoryApp? _open;
  bool _isBusy = false;
  String? _problem;
  ImportedHistory? _imported;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final imported = _imported;
    if (imported != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ImportedCard(history: imported),
          const SizedBox(height: 16),
          widget.doneAction,
        ],
      );
    }
    final onFresh = widget.onFresh;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final app in HistoryApp.values) ...[
          _source(l10n, app),
          const SizedBox(height: 10),
        ],
        if (onFresh != null)
          ChoiceCard(
            key: const ValueKey('src_fresh'),
            icon: Icons.wb_sunny_rounded,
            label: l10n.srcFresh,
            hint: l10n.srcFreshHint,
            onTap: _isBusy ? null : onFresh,
          ),
      ],
    );
  }

  Widget _source(AppLocalizations l10n, HistoryApp app) {
    final c = context.c;
    final isOpen = _open == app;
    final problem = _problem;
    return ChoiceCard(
      key: ValueKey('src_${app.name}'),
      icon: Icons.move_to_inbox_rounded,
      label: appLabel(l10n, app),
      isSelected: isOpen,
      trailing: Icon(
        isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
        color: isOpen ? c.acd : c.li,
      ),
      onTap: _isBusy
          ? null
          : () => setState(() {
              _open = isOpen ? null : app;
              _problem = null;
            }),
      child: !isOpen
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    howToExport(l10n, app),
                    style: AppText.bodySm.copyWith(color: c.tx),
                  ),
                  if (problem != null) ...[
                    const SizedBox(height: 8),
                    Text(problem, style: AppText.bodySm.copyWith(color: c.rd)),
                  ],
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const ValueKey('src_choose_file'),
                    onPressed: _isBusy ? null : () => _import(app),
                    icon: _isBusy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload_file_rounded, size: 20),
                    label: Text(_isBusy ? l10n.importing : l10n.srcChooseFile),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _import(HistoryApp app) async {
    // The import screen of another app's file shows its own progress, so
    // only the old app's file, read right here, makes the button wait.
    setState(() {
      _isBusy = app == HistoryApp.soreToday;
      _problem = null;
    });
    final imported = app == HistoryApp.soreToday
        ? await _importSoreToday()
        : await _importForeign(app);
    if (!mounted) return;
    if (imported != null) {
      await ref.read(onboardingProfileProvider.notifier).setAll({
        OnboardingProfile.keyHistory: HistorySource.imported.name,
      });
      if (!mounted) return;
      if (widget.showsResultSheet && app != HistoryApp.soreToday) {
        await Navigator.of(context).maybePop();
        return;
      }
    }
    setState(() {
      _isBusy = false;
      _imported = imported;
    });
  }

  Future<ImportedHistory?> _importForeign(HistoryApp app) async {
    final format = switch (app) {
      HistoryApp.hevy => ForeignFormat.hevy,
      HistoryApp.strong => ForeignFormat.strong,
      HistoryApp.fitbod => ForeignFormat.fitbod,
      HistoryApp.soreTodayCsv => ForeignFormat.soreToday,
      _ => ForeignFormat.fitNotes,
    };
    final result = await openForeignImport(
      context,
      ref,
      format,
      showsResult: widget.showsResultSheet,
    );
    if (result == null) return null;
    return ImportedHistory(
      app: format.label,
      workouts: result.addedWorkouts + result.updatedWorkouts,
      exercises: result.createdExercises,
      sets: result.setCount,
    );
  }

  Future<ImportedHistory?> _importSoreToday() async {
    final l10n = AppLocalizations.of(context);
    await ref.read(importControllerProvider.notifier).importFromFile();
    final state = ref.read(importControllerProvider);
    final summary = state.summary;
    switch (state.phase) {
      case ImportPhase.notAnExport:
        _problem = l10n.importNotAnExport;
      case ImportPhase.failed:
        _problem = l10n.importFailed;
      case ImportPhase.done when summary != null:
        return ImportedHistory(
          app: l10n.srcSoreToday,
          workouts: summary.workoutCount,
          sets: summary.setCount,
        );
      default:
    }
    return null;
  }
}

/// The name of [app] as the lifter knows it.
String appLabel(AppLocalizations l10n, HistoryApp app) => switch (app) {
  HistoryApp.hevy => ForeignFormat.hevy.label,
  HistoryApp.strong => ForeignFormat.strong.label,
  HistoryApp.fitNotes => ForeignFormat.fitNotes.label,
  HistoryApp.fitbod => ForeignFormat.fitbod.label,
  HistoryApp.soreToday => l10n.srcSoreToday,
  HistoryApp.soreTodayCsv => ForeignFormat.soreToday.label,
};

/// How to get the export file out of [app], in a sentence or two.
String howToExport(AppLocalizations l10n, HistoryApp app) => switch (app) {
  HistoryApp.hevy => l10n.srcHevyHow,
  HistoryApp.strong => l10n.srcStrongHow,
  HistoryApp.fitNotes => l10n.srcFitNotesHow,
  HistoryApp.fitbod => l10n.srcFitbodHow,
  HistoryApp.soreToday => l10n.srcSoreTodayHow,
  HistoryApp.soreTodayCsv => l10n.srcSoreTodayCsvHow,
};

/// What an import brought: workouts, and new exercises or sets.
class ImportedCard extends StatelessWidget {
  const ImportedCard({required this.history, super.key});

  final ImportedHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final exercises = history.exercises;
    final sets = history.sets;
    final parts = [
      l10n.srcImportedWorkouts(history.workouts),
      if (exercises != null) l10n.srcImportedExercises(exercises),
      if (exercises == null && sets != null) l10n.srcImportedSets(sets),
    ];
    return SurfaceCard(
      key: const ValueKey('src_imported'),
      color: c.grl,
      borderColor: c.gr.withValues(alpha: 0.3),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          IconTile(Icons.check_rounded, color: c.gr, tint: c.card),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.srcImportedTitle(history.app),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
                const SizedBox(height: 2),
                Text(
                  parts.join(' · '),
                  style: AppText.secondary.copyWith(color: c.tx),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
