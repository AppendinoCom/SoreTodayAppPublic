import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/routine_folder_providers.dart';
import '../../../data/routine_providers.dart';
import '../../../data/routine_repository.dart';
import '../../../domain/routine_folders/shelf_preview.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/button_pair.dart';
import '../../common/formatting.dart';
import '../routines/routine_sheet.dart';
import '../run_widgets.dart';
import 'library_parts.dart';
import '../../coaching/coaching.dart';

/// The Workouts tab's My routines: the first four (a folder counts as
/// one), a row to make a new one, and a link to all of them.
class RoutinesSection extends ConsumerWidget {
  const RoutinesSection({super.key});

  /// How many entries the section shows.
  static const shown = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final routines = ref.watch(routinesProvider).value;
    final shelf = ref.watch(routineShelfProvider).value;
    final count = routines?.length ?? 0;
    final managed = watchPlanManager(ref) != null;
    return LibrarySection(
      title: l10n.wkRoutinesTitle,
      action: count == 0 ? null : l10n.wkSeeAll(count),
      actionKey: const ValueKey('wk_see_all_routines'),
      onAction: () => context.push(routinesRoute),
      child: switch ((routines, shelf)) {
        (final routines?, final shelf?) when routines.isNotEmpty => LibraryList(
          children: [
            for (final entry in shelfPreview(shelf, {
              for (final r in routines) r.routine.id,
            }, limit: shown))
              _entryRow(context, ref, entry, routines),
            if (!managed)
              LibraryRow(
                key: const ValueKey('wk_new_routine'),
                icon: Icons.add_rounded,
                color: context.c.acd,
                tint: context.c.acl,
                title: l10n.rtNewRoutine,
                onTap: () => context.push(routineEditorRoute()),
              ),
          ],
        ),
        (final routines?, _) when routines.isEmpty && managed =>
          const ManagedPlanNote(),
        (final routines?, _) when routines.isEmpty => const _NoRoutines(),
        _ => const SizedBox(
          height: 80,
          child: Center(child: CircularProgressIndicator()),
        ),
      },
    );
  }

  Widget _entryRow(
    BuildContext context,
    WidgetRef ref,
    ShelfEntry entry,
    List<StoredRoutine> routines,
  ) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return switch (entry) {
      ShelfFolder(:final folder, :final count) => LibraryRow(
        key: ValueKey('wk_folder_${folder.id}'),
        icon: Icons.folder_outlined,
        title: l10n.routineName(folder.name),
        subtitle: l10n.wkFolderLine(count),
        onTap: () => context.push(routinesRoute),
      ),
      ShelfRoutine(:final routineId) => () {
        final stored = routines.firstWhere((r) => r.routine.id == routineId);
        final last = stored.lastTrainedAt;
        return LibraryRow(
          key: ValueKey('wk_routine_$routineId'),
          icon: Icons.list_alt_rounded,
          color: c.mu,
          title: l10n.routineName(stored.routine.name),
          subtitle: [
            l10n.exerciseCount(stored.routine.slots.length),
            if (last != null)
              l10n.rtLastTrained(formatDay(last, l10n.localeName)),
          ].join(' · '),
          onTap: () => openRoutine(context, ref, stored.routine),
        );
      }(),
    };
  }
}

/// No routine yet: what one is, and the two ways to the first.
class _NoRoutines extends StatelessWidget {
  const _NoRoutines();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SurfaceCard(
      key: const ValueKey('wk_no_routines'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.rtNoRoutinesTitle,
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.wkNoRoutinesLine,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          const SizedBox(height: 12),
          ButtonPair(
            primaryKey: const ValueKey('wk_no_routines_new'),
            primaryLabel: l10n.rtNewRoutine,
            onPrimary: () => context.push(routineEditorRoute()),
            secondaryKey: const ValueKey('wk_no_routines_browse'),
            secondaryLabel: l10n.rtBrowseTemplates,
            onSecondary: () => context.push(routineTemplatesRoute),
          ),
        ],
      ),
    );
  }
}
