import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/gym/equipment_catalogue.dart';
import '../../domain/gym/gym.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/equipment_glyph.dart';

String presetLabel(AppLocalizations l10n, GymPreset preset) => switch (preset) {
  GymPreset.commercial => l10n.gymPresetCommercial,
  GymPreset.home => l10n.gymPresetHome,
  GymPreset.hotel => l10n.gymPresetHotel,
  GymPreset.bodyweight => l10n.gymPresetBodyweight,
  GymPreset.outdoors => l10n.gymPresetOutdoors,
};

String presetHint(AppLocalizations l10n, GymPreset preset) => switch (preset) {
  GymPreset.commercial => l10n.gymPresetCommercialHint,
  GymPreset.home => l10n.gymPresetHomeHint,
  GymPreset.hotel => l10n.gymPresetHotelHint,
  GymPreset.bodyweight => l10n.gymPresetBodyweightHint,
  GymPreset.outdoors => l10n.gymPresetOutdoorsHint,
};

IconData presetIcon(GymPreset preset) => switch (preset) {
  GymPreset.commercial => Icons.apartment_rounded,
  GymPreset.home => Icons.home_rounded,
  GymPreset.hotel => Icons.hotel_rounded,
  GymPreset.bodyweight => Icons.accessibility_new_rounded,
  GymPreset.outdoors => Icons.park_rounded,
};

String categoryLabel(AppLocalizations l10n, EquipmentCategory category) =>
    switch (category) {
      EquipmentCategory.freeWeights => l10n.gymCategoryFreeWeights,
      EquipmentCategory.benchesRacks => l10n.gymCategoryBenchesRacks,
      EquipmentCategory.cable => l10n.gymCategoryCable,
      EquipmentCategory.machines => l10n.gymCategoryMachines,
      EquipmentCategory.bandsSuspension => l10n.gymCategoryBandsSuspension,
      EquipmentCategory.cardio => l10n.gymCategoryCardio,
      EquipmentCategory.accessories => l10n.gymCategoryAccessories,
    };

/// A card of the gym screens: the app's card surface around [child].
class GymCard extends StatelessWidget {
  const GymCard({
    required this.child,
    this.isSelected = false,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    super.key,
  });

  final Widget child;
  final bool isSelected;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
        border: Border.all(
          color: isSelected ? c.ac : c.bd,
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: context.shadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// The round mark that says which gym is trained at.
class ActiveMark extends StatelessWidget {
  const ActiveMark({required this.isOn, super.key});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isOn ? c.ac : Colors.transparent,
        border: Border.all(color: isOn ? c.ac : c.bds, width: 1.5),
      ),
      child: isOn
          ? Icon(Icons.check_rounded, size: 16, color: c.onAccent)
          : null,
    );
  }
}

/// The first pieces of a gym's equipment as small drawings, with a count
/// of the rest.
class EquipmentStrip extends StatelessWidget {
  const EquipmentStrip({required this.equipment, this.limit = 7, super.key});

  final List<String> equipment;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final shown = equipment.take(limit).toList();
    final more = equipment.length - shown.length;
    return Row(
      children: [
        for (final id in shown)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: c.seg,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: EquipmentGlyph(id, color: c.mu, size: 18),
            ),
          ),
        if (more > 0)
          Text(
            '+$more',
            style: AppText.caption.copyWith(
              color: c.mu,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

/// A preset to start a new gym from.
class PresetTile extends StatelessWidget {
  const PresetTile({required this.preset, required this.onTap, super.key});

  final GymPreset preset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(AppRadii.option),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.option),
            border: Border.all(color: c.bd),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(presetIcon(preset), size: 22, color: c.acd),
              const SizedBox(height: 8),
              Text(
                presetLabel(l10n, preset),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.secondary.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.tx,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                presetHint(l10n, preset),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(color: c.mu, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
