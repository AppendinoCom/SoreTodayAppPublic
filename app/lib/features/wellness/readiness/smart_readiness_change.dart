import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'readiness_actions.dart';
import 'readiness_providers.dart';

/// **Change** beside the Readiness line of the Smart workout screen
/// (READINESS_PLAN.md §11.6): forgets the day's answer, so the offer comes
/// back, there and on Today. Hidden once a workout of today has started.
class SmartReadinessChange extends ConsumerWidget {
  const SmartReadinessChange({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(smartReadinessViewProvider).canChange) {
      return const SizedBox.shrink();
    }
    return TextButton(
      key: const ValueKey('gen_readiness_change'),
      onPressed: () =>
          ref.read(readinessActionsProvider).answer(null, smart: true),
      child: Text(AppLocalizations.of(context).rdChange),
    );
  }
}
