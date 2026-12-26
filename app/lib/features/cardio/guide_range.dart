import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prefs_provider.dart';
import '../../domain/cardio/cardio_segment.dart';
import '../../domain/cardio/heart_zones.dart';
import '../../domain/cardio/target_range.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/heart_zones_provider.dart';

/// The zones a guided range is told in beats per minute from; `null`
/// (said in words) when the heart-rate source is None, or when nothing
/// is known of the lifter's heart: no zones of their own, no maximum and
/// no year of birth, so the zones would only be assumed.
final guideZonesProvider = Provider<HeartZones?>((ref) {
  final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
  if (prefs.heartRateSource == HeartRateSource.none) return null;
  return HeartZones.parse(prefs.heartZones) ??
      ref.watch(automaticHeartZonesProvider)?.zones;
});

/// The range [target] asks for, as [zones] tell it.
TargetRange rangeOfTarget(CardioTarget target, HeartZones? zones) =>
    targetRangeOf(target.zoneSpan, zones: zones, hasHeartSource: zones != null);

/// [range] as the lifter reads it: `118–135 bpm`, `Up to 135 bpm`, or
/// the talk test in words.
String rangeText(AppLocalizations l10n, TargetRange range) => switch (range) {
  BpmRange(low: final low?, high: final high?) => l10n.cardioRangeBpm(
    low,
    high,
  ),
  BpmRange(high: final high?) => l10n.cardioRangeUpTo(high),
  BpmRange(low: final low?) => l10n.cardioRangeFrom(low),
  BpmRange() => l10n.cardioTalkFull,
  WordedRange(:final talk) => switch (talk) {
    TalkLevel.fullSentences => l10n.cardioTalkFull,
    TalkLevel.shortSentences => l10n.cardioTalkShort,
    TalkLevel.fewWords => l10n.cardioTalkFew,
    TalkLevel.noWords => l10n.cardioTalkNone,
  },
};
