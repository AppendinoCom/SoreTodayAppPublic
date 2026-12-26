import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/onboarding_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import 'guide_actions.dart';

/// Whether Today offers the guide to a lifter who installed before
/// Wellness existed (docs/WELLNESS.md §10.2, board O5): past the first
/// start, Wellness off, and the guide never offered.
final newWellnessShownProvider = Provider<bool>((ref) {
  final prefs = ref.watch(prefsProvider).value;
  final profile = ref.watch(onboardingProfileProvider).value;
  if (prefs == null || profile == null || !profile.isCompleted) return false;
  return !prefs.wellnessActive && !prefs.wellness.guideSeen;
});

/// *New: Wellness* on Today, with *Set it up* and a close that puts it
/// away for good.
class NewWellnessCard extends ConsumerWidget {
  const NewWellnessCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(newWellnessShownProvider)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: StatsCard(
        key: const Key('today_new_wellness'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.wgNewOverline,
                    style: AppText.eyebrow.copyWith(color: c.acd),
                  ),
                ),
                IconButton(
                  key: const Key('new_wellness_close'),
                  tooltip: l10n.wgNotNow,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => ref.read(guideActionsProvider).seen(),
                  icon: Icon(Icons.close_rounded, size: 20, color: c.mu),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: c.acl,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.speed_rounded, color: c.acd, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.wgNewTitle,
                        style: AppText.cardTitle.copyWith(color: c.tx),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.wgNewBody,
                        style: AppText.bodySm.copyWith(color: c.mu),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('new_wellness_set_up'),
              onPressed: () => context.push(wellnessGuideRoute),
              child: Text(l10n.wgSetItUp),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.wgNewNote,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ],
        ),
      ),
    );
  }
}
