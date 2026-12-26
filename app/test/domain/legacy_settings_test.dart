import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/legacy_settings.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';

/// The `settings` block of an old export with nothing left at its default.
const _oldSettings = <String, Object?>{
  'weightUnit': 'lbs',
  'timerStyle': 'mini',
  'timerEnabled': false,
  'allowExtraSets': true,
  'timerBeepMode': '5sec',
  'showSchedule': false,
  'showProgressTips': false,
  'showPlatesCalculator': false,
  'platesConfig': {
    'barWeight': 15,
    'dumbbellBarWeight': 2,
    'otherBarWeight': 10,
    'availablePlates': [20, 10, 5, 2.5],
  },
};

void main() {
  test('every setting of the old app lands on its new one', () {
    final prefs = const AppPrefs().withChanges(
      legacySettingsChanges(const {'settings': _oldSettings}),
    );
    expect(prefs.weightUnit, WeightUnit.lb);
    expect(prefs.timerStyle, TimerStyle.mini);
    expect(prefs.timerEnabled, isFalse);
    expect(prefs.allowExtraSets, isTrue);
    expect(prefs.timerBeep, TimerBeep.last5);
    expect(prefs.showSchedule, isFalse);
    expect(prefs.showProgressTips, isFalse);
    expect(prefs.showPlatesCalculator, isFalse);
    expect(prefs.plates.barWeight, 15);
    expect(prefs.plates.dumbbellHandleWeight, 2);
    expect(prefs.plates.otherBarWeight, 10);
    expect(prefs.plates.plates, [20, 10, 5, 2.5]);
  });

  test('the old names of the beep and the unit are translated', () {
    String? beep(String old) =>
        legacySettingsChanges({'timerBeepMode': old})[AppPrefs.keyTimerBeep]
            as String?;
    expect(beep('off'), 'off');
    expect(beep('end'), 'end');
    expect(beep('5sec'), 'last5');
    expect(beep('10sec'), 'last10');
    expect(legacySettingsChanges(const {'weightUnit': 'kg'}), {
      AppPrefs.keyWeightUnit: 'kg',
    });
    expect(legacySettingsChanges(const {'themeMode': 'dark'}), {
      AppPrefs.keyThemeMode: 'dark',
    });
  });

  test('older exports keep the settings at the top of the file', () {
    final changes = legacySettingsChanges(const {
      'programId': 'p',
      'weightUnit': 'lbs',
      'timerEnabled': false,
    });
    expect(changes, {
      AppPrefs.keyWeightUnit: 'lb',
      AppPrefs.keyTimerEnabled: false,
    });
  });

  test('what an export lacks or garbles leaves the setting alone', () {
    expect(
      legacySettingsChanges(const {'program': <String, Object?>{}}),
      isEmpty,
    );
    final changes = legacySettingsChanges(const {
      'settings': {
        'weightUnit': 'stone',
        'timerStyle': 7,
        'timerEnabled': 'yes',
        'timerBeepMode': '30sec',
        'platesConfig': 'none',
        'showSchedule': false,
      },
    });
    expect(changes, {AppPrefs.keyShowSchedule: false});

    // The lifter's own values survive such an import.
    final before = const AppPrefs().withChanges({AppPrefs.keyWeightUnit: 'lb'});
    final after = before.withChanges(changes);
    expect(after.weightUnit, WeightUnit.lb);
    expect(after.showSchedule, isFalse);
  });

  test('a plates config with holes is filled with the defaults', () {
    final changes = legacySettingsChanges(const {
      'settings': {
        'platesConfig': {
          'barWeight': 10,
          'availablePlates': [5, 'x', 20, 5, -1],
        },
      },
    });
    final plates = const AppPrefs().withChanges(changes).plates;
    expect(plates.barWeight, 10);
    expect(plates.dumbbellHandleWeight, 2.5);
    expect(plates.otherBarWeight, 15);
    expect(plates.plates, [20, 5]);
  });
}
