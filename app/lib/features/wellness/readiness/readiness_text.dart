import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/readiness.dart';
import '../../../domain/wellness/readiness_advice.dart';
import '../../../domain/wellness/readiness_answer.dart';
import '../../../l10n/generated/app_localizations.dart';
// Today names its planned sessions; the line names them the same way.
import '../../today/today_text.dart' show upcomingName;
import '../wellness_text.dart';
import 'readiness_providers.dart';

String readinessBandName(AppLocalizations l10n, ReadinessBand band) =>
    switch (band) {
      ReadinessBand.high => l10n.rdHigh,
      ReadinessBand.moderate => l10n.rdModerate,
      ReadinessBand.low => l10n.rdLow,
    };

/// The band's colour and its light tint.
(Color, Color) readinessColors(AppPalette c, ReadinessBand band) =>
    switch (band) {
      ReadinessBand.high => (c.ac, c.acl),
      ReadinessBand.moderate => (c.am, c.aml),
      ReadinessBand.low => (c.rd, c.rdl),
    };

String readinessSourceText(AppLocalizations l10n, ReadinessSource source) =>
    switch (source) {
      ReadinessSource.watch => l10n.rdFromWatch,
      ReadinessSource.checkIn => l10n.rdFromCheckIn,
      ReadinessSource.both => l10n.rdFromBoth,
    };

/// The one line of advice of a day (§3.4, READINESS_PLAN.md §11.2), or
/// the lifter's answer to the day's offer; `null` without a Readiness.
String? readinessLineText(AppLocalizations l10n, ReadinessView view) {
  final cardio = view.plan.cardio;
  final cardioName = cardio == null ? '' : upcomingName(l10n, cardio);
  final name = view.plan.liftingName ?? cardioName;
  if (answeredLineText(l10n, view) case final answered?) return answered;
  return switch (view.line) {
    ReadinessLine.bodySignalsOff => l10n.rdLineBodySignals,
    ReadinessLine.lowHardSession => l10n.rdLineLowHard(name),
    ReadinessLine.low => l10n.rdLineLow,
    ReadinessLine.overreaching => l10n.rdLineOverreaching,
    ReadinessLine.sleepDebt => l10n.rdLineSleepDebt(
      durationText(l10n, view.sleep.bank.debt.round()),
    ),
    ReadinessLine.bouncedBack => l10n.rdLineBouncedBack,
    ReadinessLine.moderateHold => l10n.rdLineModerateHold,
    ReadinessLine.moderate => l10n.rdLineModerate(name),
    ReadinessLine.moderateCardio => l10n.rdLineModerateCardio,
    ReadinessLine.moderateFree => l10n.rdLineModerateFree,
    ReadinessLine.high => l10n.rdLineHigh(name),
    ReadinessLine.highFree => l10n.rdLineHighFree,
    null => null,
  };
}

/// The line that replaces the band's once the day's offer is answered
/// (§11.2); `null` for *Train as planned* and without an answer.
String? answeredLineText(AppLocalizations l10n, ReadinessView view) {
  final cardio = view.plan.cardio;
  final cardioName = cardio == null ? '' : upcomingName(l10n, cardio);
  final name = view.plan.liftingName ?? cardioName;
  // The day's first workout took the answer and says so itself; nothing
  // left today is lighter.
  final isTaken = view.started || name.isEmpty;
  return switch (view.chose) {
    ReadinessChoice.lighter || ReadinessChoice.hold when isTaken => null,
    ReadinessChoice.rest when name.isEmpty => l10n.rdChoseRestOnly,
    ReadinessChoice.lighter when !view.plan.lifting && cardio != null =>
      l10n.rdChoseCardio(cardioName),
    ReadinessChoice.lighter => l10n.rdChoseLighter(name),
    ReadinessChoice.hold => l10n.rdChoseHold(name),
    // What moved is no longer today's; only what is left has a name here.
    ReadinessChoice.move => l10n.rdChoseMoved,
    ReadinessChoice.rest => l10n.rdChoseRest(name),
    ReadinessChoice.asPlanned || null => null,
  };
}

/// "Plan: about 62 · in range", or with no Readiness "Today's plan: about
/// 62"; `null` with nothing planned.
String? planStrainText(AppLocalizations l10n, ReadinessView view) {
  final expected = view.plan.expectedStrain;
  if (expected == null) return null;
  final shown = expected.round();
  final target = view.target;
  if (target == null) return l10n.rdPlanPlain(shown);
  return switch (target.place(expected)) {
    StrainPlacement.inRange => l10n.rdPlanInRange(shown),
    StrainPlacement.above => l10n.rdPlanAbove(shown),
    StrainPlacement.under => l10n.rdPlanUnder(shown),
  };
}

/// "Today's range 55–75", Low "Today's range up to 35".
String rangeText(AppLocalizations l10n, StrainTarget target) => target.low <= 0
    ? l10n.rdTodaysRangeUpTo(target.high.round())
    : l10n.rdTodaysRange(target.low.round(), target.high.round());

/// The line of advice under the dials (docs/WELLNESS.md §5.2, 3).
class AdviceLine extends StatelessWidget {
  const AdviceLine({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      key: const Key('wellness_advice_line'),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: c.am),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppText.bodySm.copyWith(color: c.tx)),
          ),
        ],
      ),
    );
  }
}
