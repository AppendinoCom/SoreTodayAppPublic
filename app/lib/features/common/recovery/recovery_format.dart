import '../../../domain/recovery/recovery.dart';
import '../../../l10n/generated/app_localizations.dart';

/// A stretch of time in days and hours, rounded up to the hour:
/// `1 d 4 h`, `2 d`, `5 h`.
String daysAndHours(AppLocalizations l10n, Duration time) {
  if (time < const Duration(hours: 1)) return l10n.recUnderHour;
  final hours = (time.inMinutes / 60).ceil();
  final days = hours ~/ 24, rest = hours % 24;
  if (days == 0) return l10n.recHours(rest);
  return rest == 0 ? l10n.recDays(days) : l10n.recDaysHours(days, rest);
}

/// When a muscle is whole again: `Fresh`, or `fresh in 1 d 4 h`.
String readyLabel(AppLocalizations l10n, MuscleRecovery muscle, DateTime now) {
  final readyAt = muscle.readyAt;
  if (readyAt == null || !readyAt.isAfter(now)) return l10n.recFresh;
  return l10n.recReadyIn(daysAndHours(l10n, readyAt.difference(now)));
}
