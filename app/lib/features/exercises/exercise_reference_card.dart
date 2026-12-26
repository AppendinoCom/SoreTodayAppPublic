import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/tips_providers.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/exercise_sessions.dart';
import '../../domain/tips/tip_history.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart' show formatDay;
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';
import '../program/editor/editor_parts.dart';

/// When the progress reference of an exercise was last reset; `null` when
/// never.
final exerciseReferenceProvider = FutureProvider.autoDispose
    .family<DateTime?, String>((ref, exerciseId) {
      ref.watch(dataEpochProvider);
      return ref.watch(progressReferenceRepositoryProvider).of(exerciseId);
    });

/// Where the progress of an exercise counts from ("Use as new reference"
/// in a workout): the workout it starts at, a way to start it at another
/// workout and to let every workout count again.
class ExerciseReferenceCard extends ConsumerWidget {
  const ExerciseReferenceCard({
    required this.exerciseId,
    required this.sessions,
    required this.unit,
    super.key,
  });

  final String exerciseId;

  /// Oldest first.
  final List<ExerciseSession> sessions;
  final WeightUnit unit;

  Future<void> _put(WidgetRef ref, DateTime? resetAt) async {
    await ref
        .read(progressReferenceRepositoryProvider)
        .put(exerciseId, resetAt);
    // Open workouts count their tips and placeholders again.
    ref.read(dataEpochProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final resetAt = ref.watch(exerciseReferenceProvider(exerciseId)).value;
    final start = referenceStart([for (final s in sessions) s.at], resetAt);
    final isSet = resetAt != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.refTitle),
        StatsCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  !isSet
                      ? l10n.refAll
                      : l10n.refFrom(
                          formatDay(start ?? resetAt, l10n.localeName),
                        ),
                  key: const Key('reference_text'),
                  style: AppText.secondary.copyWith(color: c.tx),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isSet)
                    TextButton(
                      onPressed: () => _put(ref, null),
                      child: Text(l10n.refClear),
                    ),
                  TextButton(
                    onPressed: () async {
                      final picked = await _pickSession(context, start);
                      if (picked != null) await _put(ref, picked);
                    },
                    child: Text(isSet ? l10n.refMove : l10n.refChoose),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The start of the workout picked as the new reference.
  Future<DateTime?> _pickSession(BuildContext context, DateTime? current) =>
      showEditorSheet<DateTime>(context, (context) {
        final l10n = AppLocalizations.of(context);
        final c = context.c;
        return SheetForm(
          title: l10n.refPickTitle,
          subtitle: l10n.refPickHint,
          children: [
            for (final session in sessions.reversed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(formatDay(session.at, l10n.localeName)),
                subtitle: session.topSet == null
                    ? null
                    : Text(
                        formatSet(l10n, session.topSet!, unit),
                        style: AppText.caption.copyWith(color: c.mu),
                      ),
                trailing: session.at == current
                    ? Icon(Icons.flag_rounded, color: c.ac)
                    : null,
                onTap: () => Navigator.of(context).pop(session.at),
              ),
          ],
        );
      });
}
