import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/today/proposal_day.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/features/common/day_advice_view.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final tomorrow = ProposalDay.tomorrow(CalendarDay(2027, 1, 14));

  for (final kind in [PlannedKind.strength, PlannedKind.cardio]) {
    for (final why in AdviceWhy.values) {
      test('why ${why.name} for ${kind.name} begins with a capital', () {
        final advice = DayAdvice(kind: kind, day: tomorrow, why: why);
        for (final language in AppLanguage.values) {
          final text = adviceWhyText(
            lookupAppLocalizations(Locale(language.code)),
            advice,
            liftedWhat: 'Upper B',
            cardioWhat: 'run',
          );
          expect(text[0], text[0].toUpperCase(), reason: language.code);
        }
      });
    }
  }

  test('the day is written small only inside the sentence', () {
    final advice = DayAdvice(
      kind: PlannedKind.strength,
      day: tomorrow,
      why: AdviceWhy.doneToday,
    );
    expect(
      adviceWhyText(
        lookupAppLocalizations(const Locale('sk')),
        advice,
        liftedWhat: 'Upper B',
      ),
      'Zajtra · piatok: dnes už máš odtrénované Upper B.',
    );
  });
}
