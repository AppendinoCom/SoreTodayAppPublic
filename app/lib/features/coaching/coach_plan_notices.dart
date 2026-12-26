import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account/plan_manager_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/notice/notice.dart';
import '../settings/account/account_controller.dart';

/// Says once per sync that a change to the plan was not kept because the
/// lifter's coach manages it; the change is already back as the coach
/// left it. Sits under the app's notice host.
class CoachPlanNotices extends ConsumerWidget {
  const CoachPlanNotices({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Kept loaded, so that the notice can name the coach on any screen.
    ref.watch(planManagerProvider);
    ref.listen(accountControllerProvider.select((s) => s.coachReverts), (
      before,
      now,
    ) {
      if (before == null || now <= before) return;
      final l10n = AppLocalizations.of(context);
      final manager = ref.read(planManagerProvider).value;
      Notices.of(context).info(
        manager == null
            ? l10n.coachChangeNotKeptNoName
            : l10n.coachChangeNotKept(manager.name),
      );
    });
    return child;
  }
}
