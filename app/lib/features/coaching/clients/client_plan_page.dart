import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../domain/coaching/client_plan.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/glass/glass.dart';
import '../../program/run_widgets.dart';
import 'client_plan_parts.dart';
import 'coach_clients_page.dart';

/// What a client trains from, as their coach manages it: the program they
/// follow and starting, pausing or switching it; their programs, routines
/// and folders to read and to take out. Changing what a program or routine
/// holds is done on the coach's own copy, then given again
/// (docs/adr/0005-coach-features.md).
class ClientPlanPage extends ConsumerWidget {
  const ClientPlanPage({required this.clientId, super.key});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(clientPlanProvider(clientId));
    final shown = shownWhileLoading(
      loaded,
      ref.read(coachCacheProvider).get<ClientPlan>(('plan', clientId)),
    );
    final name = ref
        .read(coachCacheProvider)
        .overview
        ?.client(clientId)
        ?.client
        .name;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(
          name == null ? l10n.clientPlanTitle : l10n.clientPlanOf(name),
        ),
      ),
      body: Builder(
        builder: (context) => RefreshIndicator(
          onRefresh: () => ref.refresh(clientPlanProvider(clientId).future),
          child: ListView(
            key: const ValueKey('client_plan_page'),
            padding: const EdgeInsets.fromLTRB(
              16,
              4,
              16,
              24,
            ).underBars(context),
            children: switch (loaded) {
              _ when shown != null => _content(context, ref, shown),
              AsyncError() => [
                const SizedBox(height: 80),
                LoadFailed(
                  onRetry: () => ref.invalidate(clientPlanProvider(clientId)),
                ),
              ],
              _ => const [
                SizedBox(height: 80),
                Center(child: CircularProgressIndicator()),
              ],
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    Loaded<ClientPlan> loaded,
  ) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final plan = loaded.value;
    final today =
        ref.read(coachCacheProvider).overview?.today ??
        CalendarDay.of(DateTime.now());
    final following = plan?.following;
    return [
      if (loaded.offline) ...[
        OfflineNote(empty: plan == null),
        const SizedBox(height: 16),
      ],
      if (loaded.refreshing) const RefreshingLine(),
      if (plan != null) ...[
        Eyebrow(l10n.clientRunTitle),
        const SizedBox(height: 8),
        if (following != null)
          RunCard(
            clientId: clientId,
            program: following,
            today: today,
            readOnly: loaded.readOnly,
          )
        else
          Text(
            l10n.coachNoProgram,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        if (!loaded.readOnly && plan.programs.isNotEmpty) ...[
          const SizedBox(height: 12),
          StartRunCard(clientId: clientId, plan: plan, today: today),
        ],
        const SizedBox(height: 24),
        Eyebrow(l10n.clientPrograms),
        const SizedBox(height: 8),
        _ItemList(
          empty: l10n.clientNoPrograms,
          items: [
            for (final program in plan.programs)
              _Item(
                key: 'client_program_${program.id}',
                title: l10n.plan(program.name),
                subtitle: program.run?.active ?? false
                    ? l10n.clientFollowingNow
                    : null,
                onTap: () =>
                    context.push(coachClientProgramRoute(clientId, program.id)),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Eyebrow(l10n.clientRoutines),
        const SizedBox(height: 8),
        ..._routines(context, ref, plan, readOnly: loaded.readOnly),
        const SizedBox(height: 20),
        Text(
          l10n.clientPlanEditHint,
          style: AppText.caption.copyWith(color: c.mu),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('client_plan_give'),
          onPressed: () => context.push(coachGiveRoute(clientId)),
          icon: const Icon(Icons.send_outlined, size: 18),
          label: Text(l10n.coachGivePlan),
        ),
      ],
    ];
  }

  List<Widget> _routines(
    BuildContext context,
    WidgetRef ref,
    ClientPlan plan, {
    required bool readOnly,
  }) {
    final l10n = AppLocalizations.of(context);
    final api = ref.read(clientPlanApiProvider);
    _Item routineItem(ClientRoutine routine) => _Item(
      key: 'client_routine_${routine.id}',
      title: l10n.routineName(routine.name),
      subtitle: l10n.clientExercises(routine.day.slots.length),
      onTap: () => _showRoutine(context, ref, routine, readOnly: readOnly),
    );
    final groups = [
      for (final folder in plan.folders)
        (folder: folder, routines: plan.inFolder(folder.id)),
    ];
    final loose = plan.inFolder(null);
    if (plan.routines.isEmpty && plan.folders.isEmpty) {
      return [_ItemList(empty: l10n.clientNoRoutines, items: const [])];
    }
    return [
      for (final group in groups) ...[
        Row(
          children: [
            Icon(Icons.folder_outlined, size: 18, color: context.c.mu),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.routineName(group.folder.name),
                style: AppText.cardTitleSm.copyWith(color: context.c.tx),
              ),
            ),
            if (!readOnly && api != null)
              IconButton(
                key: ValueKey('client_folder_remove_${group.folder.id}'),
                tooltip: l10n.clientRemove,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                onPressed: () => confirmRemove(
                  context,
                  ref,
                  clientId: clientId,
                  name: group.folder.name,
                  remove: () => api.deleteFolder(clientId, group.folder.id),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        _ItemList(
          empty: l10n.clientFolderEmpty,
          items: [for (final routine in group.routines) routineItem(routine)],
        ),
        const SizedBox(height: 12),
      ],
      if (loose.isNotEmpty)
        _ItemList(
          empty: '',
          items: [for (final routine in loose) routineItem(routine)],
        ),
    ];
  }

  Future<void> _showRoutine(
    BuildContext context,
    WidgetRef ref,
    ClientRoutine routine, {
    required bool readOnly,
  }) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) {
      final l10n = AppLocalizations.of(sheet);
      final api = ref.read(clientPlanApiProvider);
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            key: const ValueKey('client_routine_sheet'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.routineName(routine.name),
                style: AppText.section.copyWith(color: sheet.c.tx),
              ),
              const SizedBox(height: 12),
              PlanDayBlock(day: routine.day),
              if (!readOnly && api != null) ...[
                const SizedBox(height: 16),
                TextButton(
                  key: const ValueKey('client_routine_remove'),
                  style: TextButton.styleFrom(foregroundColor: sheet.c.rd),
                  onPressed: () async {
                    Navigator.of(sheet).pop();
                    await confirmRemove(
                      context,
                      ref,
                      clientId: clientId,
                      name: routine.name,
                      remove: () => api.deleteRoutine(clientId, routine.id),
                    );
                  },
                  child: Text(l10n.clientRemove),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _Item {
  const _Item({
    required this.key,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final String key;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
}

class _ItemList extends StatelessWidget {
  const _ItemList({required this.empty, required this.items});

  final String empty;
  final List<_Item> items;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (items.isEmpty) {
      return Text(empty, style: AppText.bodySm.copyWith(color: c.mu));
    }
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (final (index, item) in items.indexed) ...[
            if (index > 0) Divider(height: 1, color: c.divider),
            InkWell(
              key: ValueKey(item.key),
              onTap: item.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: AppText.bodySm.copyWith(color: c.tx),
                          ),
                          if (item.subtitle case final subtitle?)
                            Text(
                              subtitle,
                              style: AppText.caption.copyWith(color: c.mu),
                            ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 18, color: c.li),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
