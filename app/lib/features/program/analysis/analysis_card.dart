import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../run_widgets.dart';
import 'analysis_parts.dart';
import 'analysis_subject.dart';
import 'analysis_text.dart';

/// The plan check in brief: how many checks are on target, worth a look
/// or holding the lifter back, and the worst finding. A tap opens the
/// whole check.
class AnalysisCard extends ConsumerWidget {
  const AnalysisCard({
    required this.subject,
    this.showsEmpty = false,
    super.key,
  });

  final AnalysisSubject subject;

  /// Whether a plan with nothing to check says so, rather than leaving the
  /// card out: in an editor, where exercises are about to come.
  final bool showsEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final exercises = ref.watch(exerciseCatalogueProvider).value;
    if (exercises == null) return const SizedBox.shrink();
    final settings = ref.watch(analysisSettingsProvider);
    final check = checkPlan(subject, exercises, settings);
    if (check.isEmpty && !showsEmpty) return const SizedBox.shrink();
    final words = AnalysisWords(l10n, check);
    final summary = check.summary;
    final worst = summary.worst;
    return SurfaceCard(
      key: const Key('analysis_card'),
      onTap: check.isEmpty
          ? null
          : () => context.push(planAnalysisRoute, extra: subject),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.insights_rounded, size: 18, color: c.ac),
              const SizedBox(width: 8),
              Expanded(child: Eyebrow(l10n.anTitle)),
              if (!check.isEmpty)
                Icon(Icons.chevron_right_rounded, size: 20, color: c.mu),
            ],
          ),
          const SizedBox(height: 8),
          if (check.isEmpty)
            Text(l10n.anEmpty, style: AppText.bodySm.copyWith(color: c.mu))
          else ...[
            Text(
              words.counts(summary),
              style: AppText.cardTitleSm.copyWith(color: c.tx),
            ),
            const SizedBox(height: 2),
            Text(
              words.checkedFor,
              style: AppText.caption.copyWith(color: c.mu),
            ),
            const SizedBox(height: 12),
            if (worst != null)
              FindingTile(finding: worst, words: words, compact: true)
            else
              Text(
                l10n.anAllOnTarget,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
          ],
        ],
      ),
    );
  }
}
