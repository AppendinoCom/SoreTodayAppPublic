import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/gym_providers.dart';
import '../../../domain/bands/band_scale.dart';
import '../../../domain/model/choice_scale.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../stats/stats_widgets.dart';
import 'choice_group.dart';
import 'choice_look.dart';
import 'choice_presets_actions.dart';
import 'value_row.dart';

/// Edits a list that stands for the gym's bands: what the band does and
/// the band the plan aims at. The bands themselves are the gym's.
class GymBandsPanel extends ConsumerWidget {
  const GymBandsPanel({
    required this.scale,
    required this.onChanged,
    super.key,
  });

  final ChoiceScale scale;
  final ValueChanged<ChoiceScale> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final role = scale.bandRole ?? BandRole.resistance;
    final ladder = resolveChoices(scale, ref.watch(activeGymProvider)?.weights);
    final target = ladder.valueOf(scale.target);
    final caption = AppText.caption.copyWith(color: c.mu);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(
            l10n.bandRoleTitle,
            style: caption.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SegmentedPicker<BandRole>(
          values: const [BandRole.assistance, BandRole.resistance],
          selected: role,
          onChanged: (role) => onChanged(
            gymBandScale(
              role,
              target: scale.target,
            ).copyWith(values: scale.values),
          ),
          labelOf: (role) => role == BandRole.assistance
              ? l10n.bandRoleAssists
              : l10n.bandRoleResists,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 12),
          child: Text(
            role == BandRole.assistance
                ? l10n.bandRoleAssistsHelp
                : l10n.bandRoleResistsHelp,
            style: caption,
          ),
        ),
        ChoiceGroup(
          children: [
            ValueRow(
              key: const Key('band_target'),
              label: l10n.bandTarget,
              value: target?.label ?? scale.target ?? l10n.bandTargetNone,
              isPlaceholder: scale.target == null,
              leading: target == null
                  ? null
                  : ChoiceSwatch(color: target.color, size: 18),
              onTap: () async {
                final picked = await _pickTarget(context, ladder);
                if (picked == null) return;
                onChanged(
                  scale.copyWith(target: () => picked.isEmpty ? null : picked),
                );
              },
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(l10n.choiceGymBandsHelp, style: caption),
        ),
        const SizedBox(height: 8),
        ChoicePresetActions(scale: scale, onPicked: onChanged),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('band_own_list'),
            icon: const Icon(Icons.edit_note_rounded),
            label: Text(l10n.choiceUseOwnList),
            onPressed: () => onChanged(
              ChoiceScale(
                values: [
                  for (final value in ladder.values)
                    if (value.label != noBandLabel) value,
                ],
                direction: ladder.direction,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The band to aim at, from [ladder]; `''` for none, `null` when left.
  Future<String?> _pickTarget(BuildContext context, ChoiceScale ladder) =>
      showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  title: Text(l10n.bandTargetNone),
                  selected: scale.target == null,
                  onTap: () => Navigator.of(context).pop(''),
                ),
                for (final value in ladder.values)
                  ListTile(
                    leading: ChoiceSwatch(color: value.color, size: 22),
                    title: Text(value.label),
                    selected: value.isNamed(scale.target ?? ''),
                    onTap: () => Navigator.of(context).pop(value.label),
                  ),
              ],
            ),
          );
        },
      );
}
