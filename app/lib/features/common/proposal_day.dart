import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../domain/model/workout.dart';
import '../../domain/today/proposal_day.dart';
import '../../l10n/generated/app_localizations.dart';
import 'stats/stats_widgets.dart';

export '../../domain/today/proposal_day.dart';

/// The day a proposal is for: `Today`, `Tomorrow · Thursday`,
/// `Friday · in 3 days`.
String proposalDayLabel(AppLocalizations l10n, ProposalDay day) {
  if (day.isToday) return l10n.dtToday;
  final weekday = DateFormat.EEEE(l10n.localeName).format(day.day.at(12, 0));
  return day.isTomorrow
      ? l10n.tsTomorrow(weekday)
      : l10n.tsInDays(weekday, day.daysAway);
}

/// `Apple Health` or `Health Connect`, as the phone has it.
String healthStoreName(AppLocalizations l10n) =>
    defaultTargetPlatform == TargetPlatform.android
    ? l10n.healthConnect
    : l10n.healthAppleHealth;

/// The health store a workout was imported from (`Workout.importedFrom`),
/// so a run Apple Health gave an iPhone reads the same on an Android
/// phone; the phone's own store when the workout does not say.
String importStoreName(AppLocalizations l10n, String? importedFrom) =>
    switch (importedFrom) {
      importedFromAppleHealth => l10n.healthAppleHealth,
      importedFromHealthConnect => l10n.healthConnect,
      _ => healthStoreName(l10n),
    };

/// The day a proposal is for, as a pill near its title; today's in the
/// accent, any other day muted so it is never taken for today's.
class ProposalDayPill extends StatelessWidget {
  const ProposalDayPill(this.day, {super.key});

  final ProposalDay day;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InfoPill(
      proposalDayLabel(AppLocalizations.of(context), day),
      key: const ValueKey('proposal_day'),
      icon: day.isToday ? Icons.today_rounded : Icons.event_rounded,
      color: day.isToday ? c.acd : c.am,
    );
  }
}
