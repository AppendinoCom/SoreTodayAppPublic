import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/settings/effort_scale.dart';
import 'package:soretoday/features/workout/tips/tip_banner.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  String text(WeekKind kind, num? rir) =>
      easyWeekBannerText(l10n, kind, rir, EffortScale.rir);

  test('a deload names its light target as a limit', () {
    expect(
      text(WeekKind.deload, 3),
      'Deload · RIR 3 or more. Go lighter today.',
    );
  });

  test('a deload marked on a hard week leaves the hard target out', () {
    // Seen on the simulator: "Deload · RIR 0 or more" on a week planned
    // to failure and marked a deload.
    expect(text(WeekKind.deload, 0), 'Deload · go lighter today.');
    expect(text(WeekKind.deload, 2), 'Deload · go lighter today.');
  });

  test('an intro week leaves a target of failure out', () {
    expect(text(WeekKind.intro, 0), 'Intro week · stay well short of failure.');
    expect(
      text(WeekKind.intro, 2),
      'Intro week · RIR 2 or more. Stay well short of failure.',
    );
  });
}
