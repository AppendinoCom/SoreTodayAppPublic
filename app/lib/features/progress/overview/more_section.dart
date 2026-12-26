import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../history/history_model.dart';
import '../../program/library/library_parts.dart';

/// The rest of Progress: how rested the muscles are, the records and
/// every exercise's history.
class ProgressMore extends ConsumerWidget {
  const ProgressMore({required this.entries, super.key});

  final List<HistoryEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final from = ref.watch(clockProvider)().subtract(const Duration(days: 28));
    final records = entries
        .where((e) => e.workout.startedAt.isAfter(from))
        .fold(0, (sum, e) => sum + e.recordCount);
    return LibrarySection(
      title: l10n.pvMore,
      child: LibraryList(
        children: [
          LibraryRow(
            key: const Key('progress_more_recovery'),
            icon: Icons.battery_charging_full_rounded,
            color: c.gr,
            tint: c.grl,
            title: l10n.pvRecovery,
            subtitle: l10n.pvRecoverySub,
            onTap: () => context.push(recoveryRoute),
          ),
          LibraryRow(
            key: const Key('progress_more_records'),
            icon: Icons.emoji_events_outlined,
            color: c.am,
            tint: c.aml,
            title: l10n.pvRecords,
            subtitle: l10n.pvRecordsSub(records),
            onTap: () => context.push(recordsRoute),
          ),
          LibraryRow(
            key: const Key('progress_more_exercises'),
            icon: Icons.list_alt_rounded,
            color: c.bl,
            tint: c.bll,
            title: l10n.pvExercises,
            subtitle: l10n.pvExercisesSub,
            onTap: () => context.push(exercisesRoute),
          ),
        ],
      ),
    );
  }
}
