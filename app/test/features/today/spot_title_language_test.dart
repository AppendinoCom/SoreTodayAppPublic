import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/plan_texts.dart';
import 'package:soretoday/features/today/today_text.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';
import 'package:soretoday/l10n/plan_texts_delegate.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('sk'));

  setUp(
    () => keepPlanTexts(
      'sk',
      const PlanTexts({'Day 2: Upper': 'Deň 2: Vrch', 'Arm Day': 'Ruky'}),
    ),
  );
  tearDown(() => keepPlanTexts('sk', PlanTexts.none));

  String title(String name) => spotTitle(l10n, day: 2, name: name);

  test('a translated day says its number once', () {
    expect(title('Day 2: Upper'), l10n.tsSpotNoWeek(2, 'Vrch'));
    expect(title('Arm Day'), l10n.tsSpotNoWeek(2, 'Ruky'));
  });

  test('a day named by the lifter stays as they wrote it', () {
    expect(title('Day 2: Moje ruky'), l10n.tsSpotNoWeek(2, 'Moje ruky'));
    expect(title('Day 2'), l10n.tsSpotDayOnly(2));
  });
}
