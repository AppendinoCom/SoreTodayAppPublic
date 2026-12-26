import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../common/unit_text.dart';

String themeLabel(AppLocalizations l10n, AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => l10n.settingsThemeSystem,
  AppThemeMode.light => l10n.settingsThemeLight,
  AppThemeMode.dark => l10n.settingsThemeDark,
};

String unitLabel(AppLocalizations l10n, WeightUnit unit) => switch (unit) {
  WeightUnit.kg => '${l10n.settingsUnitKg} (kg)',
  WeightUnit.lb => '${l10n.settingsUnitLb} (lb)',
};

/// A step of suggested weights: `Automatic`, `1 kg`, `2.5 lb`.
String weightStepLabel(
  AppLocalizations l10n,
  WeightUnit unit,
  SuggestedWeightStep step,
) {
  final shown = step.stepIn(unit);
  return shown == null
      ? l10n.settingsWeightStepUsual
      : '${formatNumber(shown, l10n.localeName)} ${unit.shownIn(l10n.localeName)}';
}

String timerStyleLabel(AppLocalizations l10n, TimerStyle style) =>
    switch (style) {
      TimerStyle.normal => l10n.settingsTimerStyleNormal,
      TimerStyle.mini => l10n.settingsTimerStyleMini,
      TimerStyle.automatic => l10n.settingsTimerStyleAutomatic,
    };

String timerStyleHint(AppLocalizations l10n, TimerStyle style) =>
    switch (style) {
      TimerStyle.normal => l10n.settingsTimerStyleNormalHint,
      TimerStyle.mini => l10n.settingsTimerStyleMiniHint,
      TimerStyle.automatic => l10n.settingsTimerStyleAutomaticHint,
    };

String timerBeepLabel(AppLocalizations l10n, TimerBeep beep) => switch (beep) {
  TimerBeep.off => l10n.settingsTimerBeepOff,
  TimerBeep.end => l10n.settingsTimerBeepEnd,
  TimerBeep.last5 => l10n.settingsTimerBeepLast5,
  TimerBeep.last10 => l10n.settingsTimerBeepLast10,
};

String timerBeepHint(AppLocalizations l10n, TimerBeep beep) => switch (beep) {
  TimerBeep.off => l10n.settingsTimerBeepOffHint,
  TimerBeep.end => l10n.settingsTimerBeepEndHint,
  TimerBeep.last5 => l10n.settingsTimerBeepLast5Hint,
  TimerBeep.last10 => l10n.settingsTimerBeepLast10Hint,
};

/// A stored weight the way the lifter reads it, without its unit: `44.1`.
String shownWeight(AppLocalizations l10n, WeightUnit unit, num kilograms) =>
    formatNumber(unit.fromKg(kilograms), l10n.localeName);

/// A stored weight with its unit: `20 kg`, `44.1 lb`.
String weightLabel(AppLocalizations l10n, WeightUnit unit, num kilograms) =>
    '${shownWeight(l10n, unit, kilograms)} ${unit.shownIn(l10n.localeName)}';
