import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/gym_providers.dart';
import '../../domain/gym/gym.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/option_sheet.dart';
import '../common/stats/stats_widgets.dart';
import 'gym_actions.dart';
import 'gym_widgets.dart';
import '../common/glass/glass.dart';

/// The lifter's gyms: which one they train at, and the way to add, edit,
/// copy and delete one.
class GymsScreen extends ConsumerWidget {
  const GymsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final gyms = ref.watch(gymsProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.gymListTitle)),
      body: gyms.when(
        skipLoadingOnReload: true,
        data: (gyms) => _GymList(gyms: gyms),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.loadFailed),
              TextButton(
                onPressed: () => ref.invalidate(gymsProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GymList extends ConsumerWidget {
  const _GymList({required this.gyms});

  final List<Gym> gyms;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final activeId = ref.watch(usualGymProvider)?.id;
    final controller = ref.read(gymsProvider.notifier);
    void setActive(String? id) {
      HapticFeedback.selectionClick();
      controller.setActive(id);
    }

    final add = FilledButton.icon(
      key: const Key('gym_add'),
      onPressed: () => context.push(gymEditorRoute()),
      icon: const Icon(Icons.add_rounded),
      label: Text(l10n.gymAdd),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32).underBars(context),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 18),
          child: Text(
            l10n.gymListIntro,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ),
        if (gyms.isEmpty) ...[
          EmptyHint(
            icon: Icons.fitness_center_rounded,
            title: l10n.gymListEmptyTitle,
            body: l10n.gymListEmptyBody,
          ),
          add,
        ] else ...[
          for (final gym in gyms)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _GymRow(
                gym: gym,
                isActive: gym.id == activeId,
                onActive: () => setActive(gym.id),
              ),
            ),
          GymCard(
            key: const Key('gym_none'),
            isSelected: activeId == null,
            onTap: () => setActive(null),
            child: Row(
              children: [
                ActiveMark(isOn: activeId == null),
                const SizedBox(width: 14),
                Expanded(
                  child: _Titles(
                    title: l10n.gymNone,
                    subtitle: l10n.gymNoneHint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          add,
        ],
      ],
    );
  }
}

enum _GymAction { edit, duplicate, delete }

/// One gym: a tap on its mark trains there, a tap on the rest edits it.
class _GymRow extends ConsumerWidget {
  const _GymRow({
    required this.gym,
    required this.isActive,
    required this.onActive,
  });

  final Gym gym;
  final bool isActive;
  final VoidCallback onActive;

  Future<void> _more(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Widget icon(IconData data, [Color? color]) =>
        Icon(data, size: 20, color: color ?? c.mu);
    final chosen = await showOptionSheet<_GymAction>(
      context,
      title: gym.name,
      groups: [
        SheetOptionGroup([
          SheetOption(
            _GymAction.edit,
            l10n.gymEdit,
            leading: icon(Icons.edit_outlined),
          ),
          SheetOption(
            _GymAction.duplicate,
            l10n.gymDuplicate,
            leading: icon(Icons.copy_rounded),
          ),
          SheetOption(
            _GymAction.delete,
            l10n.gymDelete,
            leading: icon(Icons.delete_outline_rounded, c.rd),
          ),
        ]),
      ],
    );
    if (!context.mounted) return;
    switch (chosen?.firstOrNull) {
      case _GymAction.edit:
        await context.push(gymEditorRoute(gym.id));
      case _GymAction.duplicate:
        await duplicateGym(context, ref, gym);
      case _GymAction.delete:
        await deleteGym(context, ref, gym);
      case null:
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final equipment = gym.equipmentInOrder;
    return GymCard(
      key: Key('gym_${gym.id}'),
      isSelected: isActive,
      padding: const EdgeInsets.fromLTRB(4, 6, 2, 6),
      onTap: () => context.push(gymEditorRoute(gym.id)),
      child: Row(
        children: [
          Semantics(
            button: true,
            selected: isActive,
            label: l10n.gymSetActive(gym.name),
            child: InkResponse(
              key: Key('gym_active_${gym.id}'),
              radius: 24,
              onTap: onActive,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: ActiveMark(isOn: isActive),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Titles(
                    title: gym.name,
                    subtitle: l10n.gymEquipmentCount(equipment.length),
                    tag: isActive ? l10n.gymActive : null,
                  ),
                  if (equipment.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    EquipmentStrip(equipment: equipment, limit: 6),
                  ],
                ],
              ),
            ),
          ),
          IconButton(
            key: Key('gym_more_${gym.id}'),
            tooltip: l10n.gymMore,
            icon: Icon(Icons.more_horiz_rounded, color: c.mu),
            onPressed: () => _more(context, ref),
          ),
        ],
      ),
    );
  }
}

class _Titles extends StatelessWidget {
  const _Titles({required this.title, required this.subtitle, this.tag});

  final String title;
  final String subtitle;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.cardTitle.copyWith(color: c.tx),
              ),
            ),
            if (tag != null) ...[
              const SizedBox(width: 8),
              InfoPill(tag!, color: c.acd, tint: c.acl),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(subtitle, style: AppText.caption.copyWith(color: c.mu)),
      ],
    );
  }
}
