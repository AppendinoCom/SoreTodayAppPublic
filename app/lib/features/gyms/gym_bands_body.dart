import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/gym/gym.dart';
import '../../domain/gym/gym_band_edit.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/choice_look.dart';
import '../common/sentence_case.dart';
import '../common/unit_text.dart';
import 'gym_band_sheet.dart';
import 'gym_weights_logic.dart';

/// What the gym says about its bands, in one line.
String bandsSummary(AppLocalizations l10n, GymWeights weights) {
  final bands = weights.bandList;
  if (bands.isEmpty) return l10n.gymBandsUnlisted;
  final labels = bandLabels(bands);
  return l10n.gymBandsSummary(
    bands.fold(0, (sum, band) => sum + band.count),
    labels.first,
    labels.last,
  );
}

/// A band's resistance as the lifter reads it, in their unit; `null`
/// when not known.
String? bandStrength(AppLocalizations l10n, WeightUnit unit, GymBand band) {
  final min = band.minKg;
  final max = band.maxKg;
  if (min == null || max == null) return null;
  if (min == max) return gymWeight(l10n, unit, min);
  return '${l10n.gymBandRange(_number(unit, min, l10n), _number(unit, max, l10n))} ${unit.shownIn(l10n.localeName)}';
}

String _number(WeightUnit unit, double kg, AppLocalizations l10n) =>
    gymWeight(l10n, unit, kg).split(' ').first;

/// The bands of the gym, lightest first: each with its colour, name and
/// resistance; a tap edits one, a drag reorders. With none listed, a
/// common set to start from.
class GymBandsBody extends StatelessWidget {
  const GymBandsBody({
    required this.weights,
    required this.unit,
    required this.onChanged,
    super.key,
  });

  final GymWeights weights;
  final WeightUnit unit;
  final ValueChanged<GymWeights> onChanged;

  List<GymBand> get _bands => weights.bandList;

  void _set(List<GymBand> bands) => onChanged(withBands(weights, bands));

  Future<void> _edit(BuildContext context, int index) async {
    final edit = await showGymBandSheet(
      context,
      band: _bands[index],
      label: bandLabels(_bands)[index],
      unit: unit,
    );
    if (edit == null) return;
    _set(
      edit.isRemoved
          ? removedBand(_bands, index)
          : replacedBand(_bands, index, edit.band!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final caption = AppText.caption.copyWith(color: c.mu);
    final labels = bandLabels(_bands);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _bands.isEmpty ? l10n.gymBandsEmpty : l10n.gymBandsHint,
          style: caption,
        ),
        const SizedBox(height: 8),
        if (_bands.isEmpty) ..._starters(context, l10n),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: _bands.length,
          onReorderItem: (from, to) => _set(movedBand(_bands, from, to)),
          itemBuilder: (context, index) {
            final band = _bands[index];
            final strength = bandStrength(l10n, unit, band);
            final details = [
              ?strength,
              if (band.count > 1) l10n.gymWeightTimes(band.count),
            ].join(' · ');
            return ListTile(
              key: ValueKey('gym_band_$index'),
              contentPadding: const EdgeInsets.only(left: 4),
              leading: ChoiceSwatch(color: band.color, size: 24),
              title: Text(labels[index]),
              subtitle: details.isEmpty ? null : Text(details),
              onTap: () => _edit(context, index),
              trailing: ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.drag_handle_rounded, color: c.li),
                ),
              ),
            );
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('gym_band_add'),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.gymBandAdd),
            onPressed: () async {
              final bands = addedBand(_bands);
              _set(bands);
              await _edit(context, bands.length - 1);
            },
          ),
        ),
        if (_bands.where((band) => band.hasStrength).length > 1)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('gym_bands_sort'),
              icon: const Icon(Icons.sort_rounded),
              label: Text(l10n.gymBandsSort),
              onPressed: () => _set(sortedByStrength(_bands)),
            ),
          ),
      ],
    );
  }

  List<Widget> _starters(BuildContext context, AppLocalizations l10n) {
    final c = context.c;
    Widget starter(String key, String label, BandStarter kind) => ListTile(
      key: Key(key),
      contentPadding: const EdgeInsets.only(left: 4),
      title: Text(label),
      subtitle: Row(
        children: [
          for (final band in bandStarter(kind))
            Padding(
              padding: const EdgeInsets.only(right: 4, top: 4),
              child: ChoiceSwatch(color: band.color, size: 12),
            ),
        ],
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: c.li),
      onTap: () => _set(bandStarter(kind)),
    );
    return [
      Text(
        l10n.gymBandsStartFrom.upperIn(context),
        style: AppText.eyebrow.copyWith(color: c.li),
      ),
      starter(
        'gym_bands_power',
        l10n.gymBandsStartPower,
        BandStarter.powerBands,
      ),
      starter('gym_bands_mini', l10n.gymBandsStartMini, BandStarter.miniBands),
    ];
  }
}
