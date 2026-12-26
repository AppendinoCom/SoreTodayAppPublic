import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../common/unit_text.dart';
import 'plates_widgets.dart';
import 'settings_labels.dart';
import 'settings_widgets.dart';
import '../common/glass/glass.dart';

enum _AddProblem { invalid, duplicate }

/// The bars and plates the calculator counts with, edited in the lifter's
/// unit and saved in kilograms as they type.
class PlatesPage extends ConsumerStatefulWidget {
  const PlatesPage({super.key});

  @override
  ConsumerState<PlatesPage> createState() => _PlatesPageState();
}

class _PlatesPageState extends ConsumerState<PlatesPage> {
  final _bar = TextEditingController();
  final _dumbbell = TextEditingController();
  final _otherBar = TextEditingController();
  final _newPlate = TextEditingController();
  _AddProblem? _addProblem;
  bool _filled = false;

  AppPrefs get _prefs => ref.read(prefsProvider).value ?? const AppPrefs();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    _fillBars(_prefs.plates);
  }

  @override
  void dispose() {
    for (final field in [_bar, _dumbbell, _otherBar, _newPlate]) {
      field.dispose();
    }
    super.dispose();
  }

  void _fillBars(PlatesConfig plates) {
    final l10n = AppLocalizations.of(context);
    final unit = _prefs.weightUnit;
    _bar.text = shownWeight(l10n, unit, plates.barWeight);
    _dumbbell.text = shownWeight(l10n, unit, plates.dumbbellHandleWeight);
    _otherBar.text = shownWeight(l10n, unit, plates.otherBarWeight);
  }

  Future<void> _save(PlatesConfig plates) =>
      ref.read(prefsProvider.notifier).set(AppPrefs.keyPlates, plates.toJson());

  /// Saves a bar's weight once what is typed is a weight.
  void _barTyped(String text, PlatesConfig Function(num kilograms) change) {
    final shown = parseNumber(text);
    if (shown == null || shown < 0) return;
    _save(change(_prefs.weightUnit.toKg(shown)));
  }

  void _addPlate() {
    final prefs = _prefs;
    final unit = prefs.weightUnit;
    final shown = parseNumber(_newPlate.text);
    if (shown == null || shown <= 0) {
      setState(() => _addProblem = _AddProblem.invalid);
      return;
    }
    final kilograms = unit.toKg(shown);
    // Two plates that read the same are one plate to the lifter.
    final isKnown = prefs.plates.plates.any(
      (plate) => unit.fromKg(plate) == unit.fromKg(kilograms),
    );
    if (isKnown || prefs.plates.hasPlate(kilograms)) {
      setState(() => _addProblem = _AddProblem.duplicate);
      return;
    }
    _save(prefs.plates.withPlate(kilograms));
    _newPlate.clear();
    setState(() => _addProblem = null);
  }

  void _restoreDefaults() {
    const defaults = PlatesConfig();
    _save(defaults);
    _fillBars(defaults);
    _newPlate.clear();
    setState(() => _addProblem = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final unit = prefs.weightUnit;
    final plates = prefs.plates;
    return GestureDetector(
      onTap: FocusManager.instance.primaryFocus?.unfocus,
      child: PageScaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(title: Text(l10n.settingsPlatesConfig)),
        body: Builder(
          // Below the scaffold: its context knows the room the bars take.
          builder: (context) => ListView(
            padding: const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              32,
            ).underBars(context),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 20),
                child: Text(
                  l10n.settingsPlatesUnitHint(unit.shownIn(l10n.localeName)),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ),
              SettingsGroup(
                label: l10n.settingsPlatesGroupBars,
                children: _barRows(l10n, unit),
              ),
              SettingsGroup(
                label: l10n.settingsPlatesGroupPlates,
                children: [
                  PlatesEditor(
                    unit: unit,
                    plates: plates.plates,
                    newPlate: _newPlate,
                    problem: switch (_addProblem) {
                      null => null,
                      _AddProblem.invalid => l10n.settingsPlatesInvalid,
                      _AddProblem.duplicate => l10n.settingsPlatesDuplicate,
                    },
                    onAdd: _addPlate,
                    onRemove: (plate) =>
                        _save(_prefs.plates.withoutPlate(plate)),
                  ),
                ],
              ),
              Center(
                child: TextButton(
                  onPressed: _restoreDefaults,
                  child: Text(l10n.settingsPlatesRestore),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _barRows(AppLocalizations l10n, WeightUnit unit) {
    final c = context.c;
    return [
      BarWeightRow(
        fieldKey: const ValueKey('plates_bar'),
        icon: Icons.fitness_center_rounded,
        color: c.bl,
        tint: c.bll,
        title: l10n.settingsPlatesBarbell,
        unit: unit,
        controller: _bar,
        onChanged: (text) => _barTyped(
          text,
          (kilograms) => _prefs.plates.copyWith(barWeight: kilograms),
        ),
      ),
      BarWeightRow(
        fieldKey: const ValueKey('plates_dumbbell'),
        icon: Icons.sports_gymnastics_rounded,
        color: c.pu,
        tint: c.pul,
        title: l10n.settingsPlatesDumbbell,
        subtitle: l10n.settingsPlatesDumbbellHint,
        unit: unit,
        controller: _dumbbell,
        onChanged: (text) => _barTyped(
          text,
          (kilograms) =>
              _prefs.plates.copyWith(dumbbellHandleWeight: kilograms),
        ),
      ),
      BarWeightRow(
        fieldKey: const ValueKey('plates_other_bar'),
        icon: Icons.horizontal_rule_rounded,
        color: c.am,
        tint: c.aml,
        title: l10n.settingsPlatesOtherBar,
        subtitle: l10n.settingsPlatesOtherBarHint,
        unit: unit,
        controller: _otherBar,
        onChanged: (text) => _barTyped(
          text,
          (kilograms) => _prefs.plates.copyWith(otherBarWeight: kilograms),
        ),
      ),
    ];
  }
}
