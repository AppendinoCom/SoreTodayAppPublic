import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/import/foreign_exercises.dart';
import '../../../domain/import/foreign_history.dart';
import '../../../domain/import/foreign_import.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../settings_widgets.dart';
import 'foreign_import_controller.dart';
import 'foreign_import_sheets.dart';
import 'foreign_import_widgets.dart';
import '../../common/glass/glass.dart';
import '../../common/notice/notice.dart';

/// What a file of another app brings, before anything is saved: the
/// counts, the unit when the file does not say it, whether walks come in
/// too, and the names that were not found, each of which the lifter may
/// point at an exercise.
class ForeignImportScreen extends ConsumerWidget {
  const ForeignImportScreen({this.showsResult = true, super.key});

  /// Shows what was imported in a sheet before closing. Without it the
  /// screen only closes with the result, for a caller that shows it itself.
  final bool showsResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(foreignImportControllerProvider);
    if (state == null) {
      // Left after saving, or opened without a file.
      return PageScaffold(extendBodyBehindAppBar: true, appBar: GlassAppBar());
    }
    final preview = state.preview;
    final app = state.format.label;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) ref.read(foreignImportControllerProvider.notifier).close();
      },
      child: PageScaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(title: Text(l10n.extPreviewTitle(app))),
        body: Builder(
          // Below the scaffold: its context knows the room the bars take.
          builder: (context) => ListView(
            key: const ValueKey('ext_preview'),
            padding: const EdgeInsets.fromLTRB(
              20,
              4,
              20,
              28,
            ).underBars(context),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 18),
                child: Text(
                  l10n.extPreviewIntro(app),
                  style: AppText.bodySm.copyWith(color: context.c.mu),
                ),
              ),
              _Contents(preview: preview),
              if (!preview.history.isUnitStated) _UnitChoice(state: state),
              if (preview.history.walks.isNotEmpty) _WalksChoice(state: state),
              ..._notes(l10n, preview),
              _Unmatched(state: state),
            ],
          ),
        ),
        bottomNavigationBar: _SaveBar(state: state, showsResult: showsResult),
      ),
    );
  }

  List<Widget> _notes(AppLocalizations l10n, ForeignImport preview) => [
    if (preview.history.skippedRows > 0)
      NoteBox(text: l10n.extSkippedNote(preview.history.skippedRows)),
  ];
}

class _Contents extends StatelessWidget {
  const _Contents({required this.preview});

  final ForeignImport preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final day = DateFormat.yMMMd(l10n.localeName);
    final first = preview.firstDay, last = preview.lastDay;
    return SettingsGroup(
      label: l10n.extGroupContents,
      children: [
        StatRow(label: l10n.extWorkouts, value: '${preview.workouts.length}'),
        StatRow(label: l10n.extSets, value: '${preview.setCount}'),
        if (first != null && last != null)
          StatRow(
            label: l10n.extDates,
            isCount: false,
            value: first == last
                ? day.format(first)
                : l10n.extDateRange(day.format(first), day.format(last)),
          ),
        StatRow(label: l10n.extMatched, value: '${preview.matchedCount}'),
        StatRow(label: l10n.extCreated, value: '${preview.createdCount}'),
      ],
    );
  }
}

/// kg or lb, for a file that does not say.
class _UnitChoice extends ConsumerWidget {
  const _UnitChoice({required this.state});

  final ForeignImportState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Text(
              l10n.extUnitGroup,
              style: AppText.secondary.copyWith(
                fontWeight: FontWeight.w500,
                color: context.c.mu,
              ),
            ),
          ),
          SegmentedButton<ForeignWeightUnit>(
            key: const ValueKey('ext_unit'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ForeignWeightUnit.kg,
                label: Text(l10n.extUnitKg),
              ),
              ButtonSegment(
                value: ForeignWeightUnit.lb,
                label: Text(l10n.extUnitLb),
              ),
            ],
            selected: {state.unit},
            onSelectionChanged: state.isSaving
                ? null
                : (units) => ref
                      .read(foreignImportControllerProvider.notifier)
                      .setUnit(units.single),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              l10n.extUnitHint,
              style: AppText.caption.copyWith(color: context.c.mu),
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether workouts that are nothing but a walk come in too, for a file
/// that has some.
class _WalksChoice extends ConsumerWidget {
  const _WalksChoice({required this.state});

  final ForeignImportState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SettingsGroup(
      label: l10n.extWalksGroup,
      children: [
        SwitchTile(
          key: const ValueKey('ext_walks'),
          icon: Icons.directions_walk_rounded,
          title: l10n.extWalks,
          subtitle: l10n.extWalksHint(state.preview.history.walks.length),
          value: state.includeWalks,
          // While saving the controller keeps the preview as it is.
          onChanged: ref
              .read(foreignImportControllerProvider.notifier)
              .setIncludeWalks,
        ),
      ],
    );
  }
}

/// The names nothing was found for and those the lifter picked for.
class _Unmatched extends ConsumerWidget {
  const _Unmatched({required this.state});

  final ForeignImportState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final names = [
      for (final name in state.preview.resolved)
        if (name.origin != NameOrigin.matched) name,
    ];
    if (names.isEmpty) return const SizedBox.shrink();
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final controller = ref.read(foreignImportControllerProvider.notifier);
    return SettingsGroup(
      label: l10n.extUnmatchedGroup(names.length),
      hint: l10n.extUnmatchedBody,
      children: [
        for (final name in names)
          UnmatchedTile(
            name: name,
            pickedName: name.origin == NameOrigin.picked
                ? exercises[name.exerciseId]?.name ?? l10n.unknownExercise
                : null,
            onPick: state.isSaving
                ? null
                : () async {
                    final id = await context.push<String>(exercisePickerRoute);
                    if (id != null) await controller.pick(name.name, id);
                  },
            onUnpick: state.isSaving
                ? null
                : () => controller.pick(name.name, null),
          ),
      ],
    );
  }
}

class _SaveBar extends ConsumerWidget {
  const _SaveBar({required this.state, required this.showsResult});

  final ForeignImportState state;
  final bool showsResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.bd)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: FilledButton(
            key: const ValueKey('ext_save'),
            onPressed: state.isSaving || state.preview.workouts.isEmpty
                ? null
                : () => _save(context, ref),
            child: state.isSaving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(l10n.extImportButton(state.preview.workouts.length)),
          ),
        ),
      ),
    );
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(foreignImportControllerProvider.notifier);
    final result = await controller.save();
    if (!context.mounted) return;
    if (result == null) {
      Notices.of(context).error(l10n.extSaveFailed);
      return;
    }
    if (showsResult) await showForeignImportResult(context, result);
    if (context.mounted) Navigator.of(context).pop(result);
  }
}
