import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/wellness/workout_readiness.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import 'readiness_applier.dart';

/// Says so when the day's level was applied on its own as a workout
/// started (docs/wellness/READINESS_PLAN.md §11.3): *Push A: Readiness 28,
/// made lighter* with *Undo*. Sits under the app's notice host, so it
/// shows over the workout screen that just opened.
class ReadinessAutoNotices extends ConsumerWidget {
  const ReadinessAutoNotices({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(autoAppliedProvider, (_, applied) {
      if (applied == null) return;
      final l10n = AppLocalizations.of(context);
      Notices.of(context).undo(
        autoAppliedText(l10n, applied),
        onUndo: () =>
            ref.read(readinessApplierProvider).undo(applied.workoutId),
      );
    });
    return child;
  }
}

/// The notice's text for [applied].
String autoAppliedText(AppLocalizations l10n, AutoApplied applied) {
  final lighter = applied.level == ReadinessEase.lighter;
  final score = applied.score;
  if (lighter && applied.cardioOnly) {
    return score == null
        ? l10n.rdCardioNotice
        : l10n.rdAutoEasierNotice(applied.name, score);
  }
  if (score == null) {
    return lighter
        ? l10n.rdLighterNotice(applied.name)
        : l10n.rdHeldNotice(applied.name);
  }
  return lighter
      ? l10n.rdAutoLighterNotice(applied.name, score)
      : l10n.rdAutoHeldNotice(applied.name, score);
}
