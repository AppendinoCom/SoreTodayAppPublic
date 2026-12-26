import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/onboarding_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'getting_started_card.dart';

/// A quiet way to bring history from another app, once the "Get started"
/// list is gone and nothing was brought yet.
class ImportFromAppRow extends ConsumerWidget {
  const ImportFromAppRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final profile = ref.watch(onboardingProfileProvider).value;
    final listShows = ref.watch(gettingStartedVisibleProvider);
    if (profile == null || profile.historySource != null || listShows) {
      return const SizedBox.shrink();
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('today_import'),
        borderRadius: BorderRadius.circular(AppRadii.option),
        onTap: () => context.push(importSourcesRoute),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Icon(Icons.move_to_inbox_rounded, size: 20, color: c.mu),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.extRowTitle,
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 18, color: c.li),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
