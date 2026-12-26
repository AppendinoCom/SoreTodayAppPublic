import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/gym_providers.dart';
import '../../domain/gym/gym.dart';
import '../../domain/gym/gym_for_today.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/equipment_glyph.dart';
import '../common/option_sheet.dart';

/// The gym the lifter trains at, as a small chip for the top of a
/// screen; a tap opens [showGymSwitcher].
class GymChip extends ConsumerWidget {
  const GymChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final gym = ref.watch(activeGymProvider);
    final isToday = ref.watch(gymForTodayProvider) != null;
    final isTravel = travelPresetOf(gym?.id) != null;
    final name = gym == null
        ? l10n.gymChipNone
        : isToday
        ? l10n.gymChipToday(gym.name)
        : gym.name;
    return Semantics(
      button: true,
      label: l10n.gymChipLabel(name),
      excludeSemantics: true,
      child: Material(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('gym_chip'),
          onTap: () => showGymSwitcher(context, ref),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isTravel)
                  Icon(Icons.luggage_rounded, color: c.acd, size: 18)
                else
                  EquipmentGlyph(
                    gym == null ? 'bodyweight' : 'dumbbell',
                    color: c.acd,
                    size: 18,
                  ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(
                      color: c.tx,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.expand_more_rounded, size: 18, color: c.mu),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _none = '#none';
const _edit = '#edit';
const _new = '#new';
const _manage = '#manage';
const _makeUsual = '#usual';
const _travel = '#travel:';

/// The travelling gyms offered for a day away, in the order shown.
const _travelPresets = [
  GymPreset.hotel,
  GymPreset.bodyweight,
  GymPreset.outdoors,
];

/// A sheet to say where the lifter trains today: another of their gyms or
/// a travelling gym, for today only; or to make today's gym the usual one,
/// edit it, make a new one or open the list.
Future<void> showGymSwitcher(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final gyms = ref.read(gymsProvider).value ?? const <Gym>[];
  final active = ref.read(activeGymProvider);
  final usual = ref.read(usualGymProvider);
  final chosen = await showOptionSheet<String>(
    context,
    title: l10n.gymTodayTitle,
    selected: {active?.id ?? _none},
    groups: _switcherGroups(context, gyms, active: active, usual: usual),
  );
  final value = chosen?.firstOrNull;
  if (value == null || !context.mounted) return;
  final controller = ref.read(gymsProvider.notifier);
  switch (value) {
    case _edit:
      await context.push(gymEditorRoute(active?.id));
    case _new:
      await context.push(gymEditorRoute());
    case _manage:
      await context.push(gymsRoute);
    case _makeUsual:
      unawaited(HapticFeedback.selectionClick());
      await controller.setActive(active?.id);
    case _none:
      unawaited(HapticFeedback.selectionClick());
      await controller.setActive(null);
    case final travel when travel.startsWith(_travel):
      unawaited(HapticFeedback.selectionClick());
      final preset = GymPreset.values.byName(travel.substring(_travel.length));
      await controller.travelToday(preset, travelGymName(l10n, preset));
    default:
      unawaited(HapticFeedback.selectionClick());
      await controller.setForToday(value);
  }
}

List<SheetOptionGroup<String>> _switcherGroups(
  BuildContext context,
  List<Gym> gyms, {
  required Gym? active,
  required Gym? usual,
}) {
  final l10n = AppLocalizations.of(context);
  final c = context.c;
  Widget icon(IconData data) => Icon(data, size: 20, color: c.mu);
  final isSaved = active != null && travelPresetOf(active.id) == null;
  return [
    SheetOptionGroup(title: l10n.gymTodayYours, [
      for (final gym in gyms)
        SheetOption(
          gym.id,
          gym.id == usual?.id ? l10n.gymUsualName(gym.name) : gym.name,
          leading: EquipmentGlyph('dumbbell', color: c.mu, size: 20),
        ),
      SheetOption(_none, l10n.gymNone, leading: icon(Icons.block_rounded)),
    ]),
    SheetOptionGroup(title: l10n.gymTodayTravelling, [
      for (final preset in _travelPresets)
        SheetOption(
          '$_travel${preset.name}',
          travelGymName(l10n, preset),
          leading: icon(Icons.luggage_rounded),
        ),
    ]),
    SheetOptionGroup([
      if (isSaved && active.id != usual?.id)
        SheetOption(
          _makeUsual,
          l10n.gymMakeUsual(active.name),
          leading: icon(Icons.push_pin_outlined),
        ),
      if (isSaved)
        SheetOption(_edit, l10n.gymEdit, leading: icon(Icons.edit_outlined)),
      SheetOption(_new, l10n.gymNew, leading: icon(Icons.add_rounded)),
      SheetOption(_manage, l10n.gymManage, leading: icon(Icons.tune_rounded)),
    ]),
  ];
}

/// What a travelling gym of [preset] is called.
String travelGymName(AppLocalizations l10n, GymPreset preset) =>
    switch (preset) {
      GymPreset.hotel => l10n.gymTravelHotel,
      GymPreset.outdoors => l10n.gymTravelOutdoors,
      _ => l10n.gymTravelBodyweight,
    };

/// [GymChip] as the top line of a screen's header, on its left.
class GymChipRow extends StatelessWidget {
  const GymChipRow({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: 10),
    child: Align(alignment: Alignment.centerLeft, child: GymChip()),
  );
}
