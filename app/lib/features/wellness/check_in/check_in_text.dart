import 'package:material_ui/material_ui.dart';

import '../../../domain/wellness/check_in.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../wellness_text.dart';

/// A bedtime or wake time as the phone shows times (`11:00 pm`, `23:00`,
/// after its 12/24-hour setting, as every Wellness time); *Set* for none.
String clockTimeText(
  BuildContext context,
  AppLocalizations l10n,
  ClockTime? time,
) {
  if (time == null) return l10n.ciSetTime;
  return timeOfDayText(
    context,
    TimeOfDay(hour: time.hour, minute: time.minute),
  );
}

/// What *Is that right?* says about the night of [checkIn].
String confirmNightText(
  AppLocalizations l10n,
  BuildContext context,
  CheckIn checkIn,
) {
  final from = clockTimeText(context, l10n, checkIn.bedtime);
  final to = clockTimeText(context, l10n, checkIn.wakeTime);
  final length = durationText(l10n, checkIn.nightLength ?? 0);
  return (checkIn.nightLength ?? 0) < 60
      ? l10n.ciConfirmShort(from, to, length)
      : l10n.ciConfirmLong(from, to, length);
}

/// `2 of 5`.
String answerText(AppLocalizations l10n, int answer) => l10n.ciOfFive(answer);
