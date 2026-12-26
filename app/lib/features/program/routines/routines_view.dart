import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../data/routine_providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import '../run_widgets.dart';
import 'folders/routine_shelf_list.dart';
import '../../common/glass/glass.dart';
import '../../coaching/coaching.dart';

/// The lifter's routines: start one, look into it, change it, file them
/// in folders and put them in another order, make a new one.
class RoutinesView extends ConsumerWidget {
  const RoutinesView({this.at, super.key});

  /// The folder or the routine to scroll to once the list is there.
  final String? at;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(routinesProvider)
      .when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            LoadFailed(onRetry: () => ref.invalidate(routinesProvider)),
        data: (routines) => routines.isEmpty
            ? const _NoRoutines()
            : RoutineShelfList(routines: routines, at: at),
      );
}

/// No routine yet: what one is, and the two ways to the first.
class _NoRoutines extends ConsumerWidget {
  const _NoRoutines();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (watchPlanManager(ref) != null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28).underBars(context),
        children: const [ManagedPlanNote()],
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28).underBars(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmptyHint(
            icon: Icons.fitness_center_rounded,
            title: l10n.rtNoRoutinesTitle,
            body: l10n.rtNoRoutinesBody,
          ),
          FilledButton.icon(
            onPressed: () => context.push(routineEditorRoute()),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(l10n.rtNewRoutine),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.push(routineTemplatesRoute),
            child: Text(l10n.rtBrowseTemplates),
          ),
        ],
      ),
    );
  }
}
