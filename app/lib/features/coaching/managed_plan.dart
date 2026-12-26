import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/account/plan_manager_providers.dart';
import '../../domain/coaching/plan_manager.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/glass/glass.dart';

/// The coach who manages the lifter's plan; `null` when nobody does and
/// the lifter edits it.
PlanManager? watchPlanManager(WidgetRef ref) =>
    ref.watch(planManagerProvider).value;

/// Says who manages the lifter's plan, on the screens where the plan
/// would be edited; nothing while the lifter manages it.
class ManagedPlanNote extends ConsumerWidget {
  const ManagedPlanNote({this.padding = EdgeInsets.zero, super.key});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final manager = watchPlanManager(ref);
    if (manager == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: padding,
      child: Container(
        key: const ValueKey('managed_plan_note'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.acl,
          borderRadius: BorderRadius.circular(AppRadii.cardSm),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.supervisor_account_outlined, size: 20, color: c.acd),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.coachManagesPlan(manager.name),
                    style: AppText.bodySm.copyWith(
                      color: c.tx,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.coachManagesPlanBody,
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An editor of the plan opened while a coach manages it (from a link or
/// a screen that was already open): it says why there is nothing to edit
/// instead of offering changes the server would not keep.
class ManagedPlanScreen extends StatelessWidget {
  const ManagedPlanScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24).underBars(context),
        children: [
          const ManagedPlanNote(),
          const SizedBox(height: 16),
          Text(
            l10n.coachPlanReadOnly,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }
}
