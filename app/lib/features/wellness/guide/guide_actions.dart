import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/health/health_log.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';

final guideActionsProvider = Provider(GuideActions.new);

/// What the Wellness guide's buttons change (docs/WELLNESS.md §10.2).
class GuideActions {
  GuideActions(this._ref);

  final Ref _ref;

  PrefsController get _prefs => _ref.read(prefsProvider.notifier);

  /// *Turn on Wellness*: Wellness with every card on, before the health
  /// store is asked, so the question takes the sleep and heart data with
  /// it (§1.6).
  Future<void> turnOn() async {
    await _prefs.setAll({
      WellnessPrefs.keyEnabled: true,
      for (final key in WellnessPrefs.cardKeys) key: true,
    });
    await _ref.read(wellnessSyncProvider).refresh();
  }

  /// Connects the health store, or asks for the sleep and heart data when
  /// it was connected before Wellness read them. `true` when connected.
  Future<bool> connect() async {
    final health = _ref.read(healthSwitchProvider);
    final log = _ref.read(healthLogProvider);
    if (await log.enabledSince() != null) {
      final asked = await log.since(HealthRecordKind.wellnessAccess) != null;
      if (!asked) await health.allowWellness();
      return true;
    }
    return health.turnOn();
  }

  /// The daily check-in on or off.
  Future<void> checkIn({required bool on}) =>
      _prefs.set(WellnessPrefs.keyDailyCheckIn, on);

  /// The guide was offered: the *New: Wellness* card goes for good.
  Future<void> seen() => _prefs.set(WellnessPrefs.keyGuideSeen, true);
}
