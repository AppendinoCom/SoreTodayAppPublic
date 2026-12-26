import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';

/// A workout the watch started with no phone in reach while the phone
/// had another one open (W15): the lifter keeps both or merges the
/// watch's sets into the phone's workout.
class WatchConflict {
  const WatchConflict({
    required this.watchWorkoutId,
    required this.name,
    required this.startedAt,
    required this.resolve,
  });

  final String watchWorkoutId;

  /// The program day the watch started.
  final String name;
  final DateTime startedAt;

  /// Carries out the lifter's answer.
  final Future<void> Function({required bool merge}) resolve;
}

/// The conflicts waiting for an answer, oldest first.
final watchConflictsProvider =
    NotifierProvider<WatchConflicts, List<WatchConflict>>(WatchConflicts.new);

class WatchConflicts extends Notifier<List<WatchConflict>> {
  @override
  List<WatchConflict> build() => const [];

  void add(WatchConflict conflict) => state = [...state, conflict];

  void remove(String watchWorkoutId) => state = [
    for (final c in state)
      if (c.watchWorkoutId != watchWorkoutId) c,
  ];
}

/// Watch workout ids merged into a phone workout: watch id → phone id.
final watchAliasesProvider =
    NotifierProvider<WatchAliases, Map<String, String>>(WatchAliases.new);

class WatchAliases extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  void add(String watchId, String phoneId) =>
      state = {...state, watchId: phoneId};

  /// The watch ids merged into [phoneId].
  List<String> of(String phoneId) => [
    for (final e in state.entries)
      if (e.value == phoneId) e.key,
  ];
}

/// Asks about each conflict once, over whatever screen is up.
class WatchConflictPrompt extends ConsumerWidget {
  const WatchConflictPrompt({
    required this.navigator,
    required this.child,
    super.key,
  });

  /// The app's root navigator, which the question is shown over.
  final GlobalKey<NavigatorState> Function() navigator;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(watchConflictsProvider, (previous, next) {
      final asked = {...?previous?.map((c) => c.watchWorkoutId)};
      for (final conflict in next) {
        if (!asked.contains(conflict.watchWorkoutId)) {
          _ask(context, ref, conflict);
        }
      }
    });
    return child;
  }

  Future<void> _ask(
    BuildContext context,
    WidgetRef ref,
    WatchConflict conflict,
  ) async {
    final root = navigator().currentContext;
    if (root == null) return;
    final l10n = AppLocalizations.of(root);
    final merge = await showDialog<bool>(
      context: root,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        key: const Key('watch_conflict'),
        title: Text(l10n.watchConflictTitle),
        content: Text(l10n.watchConflictBody(l10n.routineName(conflict.name))),
        actions: [
          TextButton(
            key: const Key('watch_conflict_keep'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.watchConflictKeepBoth),
          ),
          FilledButton(
            key: const Key('watch_conflict_merge'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.watchConflictMerge),
          ),
        ],
      ),
    );
    await conflict.resolve(merge: merge ?? false);
    ref.read(watchConflictsProvider.notifier).remove(conflict.watchWorkoutId);
  }
}
