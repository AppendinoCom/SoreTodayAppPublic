import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/gym/gym.dart';
import '../../domain/model/choice_scale.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/band_colour_text.dart';
import '../common/choices/choice_group.dart';
import '../common/choices/choice_look.dart';
import '../common/choices/choice_scale_editor.dart';
import '../common/choices/stepper_row.dart';
import '../common/choices/value_row.dart';
import '../common/formatting.dart';
import '../common/unit_text.dart';

/// What the band sheet gives back: the band as edited, or that it goes.
class BandEdit {
  const BandEdit.changed(GymBand this.band) : isRemoved = false;
  const BandEdit.removed() : band = null, isRemoved = true;

  final GymBand? band;
  final bool isRemoved;
}

/// Edits one band of a gym: its colour, name, resistance and count.
/// `null` when the sheet was left without Done.
Future<BandEdit?> showGymBandSheet(
  BuildContext context, {
  required GymBand band,
  required String label,
  required WeightUnit unit,
}) => showModalBottomSheet<BandEdit>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: context.c.card,
  builder: (context) => _BandSheet(band: band, label: label, unit: unit),
);

class _BandSheet extends StatefulWidget {
  const _BandSheet({
    required this.band,
    required this.label,
    required this.unit,
  });

  final GymBand band;
  final String label;
  final WeightUnit unit;

  @override
  State<_BandSheet> createState() => _BandSheetState();
}

class _BandSheetState extends State<_BandSheet> {
  late var _band = widget.band;
  late final _name = TextEditingController(text: widget.band.name ?? '');
  late final _from = TextEditingController(text: _shown(widget.band.minKg));
  late final _to = TextEditingController(
    text: widget.band.maxKg == widget.band.minKg
        ? ''
        : _shown(widget.band.maxKg),
  );

  String _shown(double? kg) {
    if (kg == null) return '';
    final shown = (widget.unit.fromKg(kg) * 10).round() / 10;
    return formatNumber(shown, 'en');
  }

  double? _kg(TextEditingController field) {
    final value = parseNumber(field.text.trim());
    if (value == null || value <= 0) return null;
    return (widget.unit.toKg(value) * 1000).round() / 1000;
  }

  @override
  void dispose() {
    _name.dispose();
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  GymBand get _edited {
    final from = _kg(_from);
    final to = _kg(_to) ?? from;
    return _band.copyWith(
      name: () => _name.text,
      minKg: () => from ?? to,
      maxKg: () => to,
    );
  }

  Future<void> _pickColour() async {
    final picked = await showColourSheet(
      context,
      ChoiceValue(_band.label, color: _band.color),
    );
    if (picked == null || picked.isEmpty || !mounted) return;
    setState(() => _band = _band.copyWith(color: picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.gymBandEdit(widget.label),
            style: AppText.section.copyWith(color: c.tx),
          ),
          const SizedBox(height: 12),
          ChoiceGroup(
            children: [
              ValueRow(
                key: const Key('gym_band_colour'),
                label: l10n.gymBandColour,
                value: bandColourText(l10n, _band),
                leading: ChoiceSwatch(color: _band.color, size: 22),
                onTap: _pickColour,
              ),
              StepperRow<int>(
                key: const ValueKey('gym_band_count'),
                label: l10n.gymBandCount,
                values: [for (var n = 1; n <= maxBandCount; n++) n],
                value: _band.count,
                onChanged: (count) =>
                    setState(() => _band = _band.copyWith(count: count)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('gym_band_name'),
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.gymBandName,
              hintText: l10n.gymBandNameHint,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.gymBandResistance(widget.unit.shownIn(l10n.localeName)),
            style: AppText.caption.copyWith(
              color: c.mu,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _numberField('gym_band_from', _from, l10n.gymBandFrom),
              ),
              const SizedBox(width: 12),
              Expanded(child: _numberField('gym_band_to', _to, l10n.gymBandTo)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 2),
            child: Text(
              l10n.gymBandResistanceHint,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                key: const Key('gym_band_remove'),
                onPressed: () =>
                    Navigator.of(context).pop(const BandEdit.removed()),
                child: Text(l10n.gymBandRemove),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('gym_band_done'),
                  onPressed: () =>
                      Navigator.of(context).pop(BandEdit.changed(_edited)),
                  child: Text(l10n.gymWeightsDone),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _numberField(String key, TextEditingController field, String label) =>
      TextField(
        key: Key(key),
        controller: field,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      );
}
