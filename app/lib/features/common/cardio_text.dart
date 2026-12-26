import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/prefs_provider.dart';
import '../../domain/cardio/cardio.dart';
import '../../domain/settings/distance_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import 'formatting.dart';
import 'unit_text.dart';

export '../../domain/settings/distance_unit.dart';

/// The unit the lifter reads and types distances in.
final distanceUnitProvider = Provider<DistanceUnit>(
  (ref) => ref.watch(
    prefsProvider.select(
      (prefs) => prefs.value?.distanceUnit ?? DistanceUnit.km,
    ),
  ),
);

/// A stored distance in [unit] as a number, to two decimals: `5,2`.
String distanceNumber(num meters, DistanceUnit unit, String locale) =>
    formatNumber(unit.fromMeters(meters), locale);

/// A stored distance with its unit: `5,2 km`.
String formatDistance(num meters, DistanceUnit unit, String locale) =>
    '${distanceNumber(meters, unit, locale)} ${unit.shownIn(locale)}';

/// A time as a clock: `25:30`, `1:05:00` past an hour.
String formatStopwatch(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${minutes.toString().padLeft(2, '0')}:$rest'
      : '$minutes:$rest';
}

/// What the lifter typed as a time, in seconds: `25:30`, `1:05:00`; a bare
/// number is minutes (`20` is twenty minutes). `null` for anything else.
int? parseStopwatch(String text) {
  final parts = text.trim().split(':');
  if (parts.any((part) => part.trim().isEmpty)) return null;
  if (parts.length == 1) {
    final minutes = parseNumber(parts.single);
    return minutes == null || minutes < 0 ? null : (minutes * 60).round();
  }
  if (parts.length > 3) return null;
  var seconds = 0;
  for (final (index, part) in parts.indexed) {
    final value = int.tryParse(part.trim());
    if (value == null || value < 0) return null;
    // Minutes and seconds after the first part stay under sixty.
    if (index > 0 && value >= 60) return null;
    seconds = seconds * 60 + value;
  }
  return seconds;
}

/// Seconds per one unit as a pace: `5:12 /km`.
String formatPace(AppLocalizations l10n, double seconds, DistanceUnit unit) =>
    l10n.cardioPace(
      formatStopwatch(seconds.round()),
      unit.shownIn(l10n.localeName),
    );

/// Units per hour as a speed: `11,5 km/h`.
String formatSpeed(AppLocalizations l10n, double speed, DistanceUnit unit) =>
    l10n.cardioSpeed(
      NumberFormat('0.0', l10n.localeName).format(speed),
      unit.shownIn(l10n.localeName),
    );

/// The pace and the speed of a time over a distance: `5:12 /km ·
/// 11,5 km/h`; empty without both.
String paceAndSpeed(
  AppLocalizations l10n,
  num? seconds,
  num? meters,
  DistanceUnit unit,
) {
  final pace = paceOf(seconds, meters, unit);
  final speed = speedOf(seconds, meters, unit);
  if (pace == null || speed == null) return '';
  return '${formatPace(l10n, pace, unit)} · ${formatSpeed(l10n, speed, unit)}';
}

/// What a set logged by distance came to: `25:30 · 5,2 km`.
String cardioDone(
  AppLocalizations l10n,
  int? seconds,
  num? meters,
  DistanceUnit unit,
) => [
  if (seconds != null) formatStopwatch(seconds),
  if (meters != null) formatDistance(meters, unit, l10n.localeName),
].join(' · ');
