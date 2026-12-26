import 'app_prefs.dart';

/// The settings an export of the old SoreToday app carries, as changes to
/// [AppPrefs] by storage key (apply them with `AppPrefs.withChanges`).
///
/// Newer exports keep them under `settings`, older ones at the top of the
/// file. A setting the export does not have, or has in a form this app does
/// not know, is left out, so the lifter's current value stays.
Map<String, Object?> legacySettingsChanges(Map<String, Object?> export) {
  final nested = export['settings'];
  final source = nested is Map<String, Object?> ? nested : export;
  final plates = source['platesConfig'];
  return {
    AppPrefs.keyWeightUnit: ?_weightUnits[source['weightUnit']],
    AppPrefs.keyThemeMode: ?_themeModes[source['themeMode']],
    AppPrefs.keyTimerEnabled: ?_flag(source['timerEnabled']),
    AppPrefs.keyTimerStyle: ?_timerStyles[source['timerStyle']],
    AppPrefs.keyTimerBeep: ?_timerBeeps[source['timerBeepMode']],
    AppPrefs.keyAllowExtraSets: ?_flag(source['allowExtraSets']),
    AppPrefs.keyShowProgressTips: ?_flag(source['showProgressTips']),
    AppPrefs.keyShowPlatesCalculator: ?_flag(source['showPlatesCalculator']),
    AppPrefs.keyShowSchedule: ?_flag(source['showSchedule']),
    if (plates is Map<String, Object?>) AppPrefs.keyPlates: _plates(plates),
  };
}

const _weightUnits = {'kg': 'kg', 'lbs': 'lb', 'lb': 'lb'};

const _themeModes = {'system': 'system', 'light': 'light', 'dark': 'dark'};

const _timerStyles = {
  'normal': 'normal',
  'mini': 'mini',
  'automatic': 'automatic',
};

const _timerBeeps = {
  'off': 'off',
  'end': 'end',
  '5sec': 'last5',
  '10sec': 'last10',
};

bool? _flag(Object? value) => value is bool ? value : null;

/// The old app kept the same weights, in kilograms, under other names.
Map<String, Object?> _plates(Map<String, Object?> old) =>
    PlatesConfig.fromJson({
      'bar': old['barWeight'],
      'dumbbell': old['dumbbellBarWeight'],
      'otherBar': old['otherBarWeight'],
      'plates': old['availablePlates'],
    }).toJson();
