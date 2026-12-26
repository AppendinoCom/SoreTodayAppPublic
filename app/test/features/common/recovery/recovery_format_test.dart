import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/features/common/recovery/body_figure.dart';
import 'package:soretoday/features/common/recovery/body_shapes.dart';
import 'package:soretoday/features/common/recovery/recovery_format.dart';
import 'package:soretoday/domain/recovery/muscle_load.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final now = DateTime(2026, 12, 5, 9);

  test('a stretch of time reads in days and hours, rounded up', () {
    expect(daysAndHours(en, const Duration(minutes: 20)), 'under 1 h');
    expect(daysAndHours(en, const Duration(hours: 4, minutes: 1)), '5 h');
    expect(daysAndHours(en, const Duration(hours: 24)), '1 d');
    expect(daysAndHours(en, const Duration(hours: 51, minutes: 30)), '2 d 4 h');
    expect(daysAndHours(en, const Duration(hours: 28)), '1 d 4 h');
  });

  test('a muscle is fresh, or says when it will be', () {
    MuscleRecovery chest(DateTime? readyAt) =>
        MuscleRecovery(muscle: 'Chest', freshness: 0.5, readyAt: readyAt);
    expect(readyLabel(en, chest(null), now), 'Fresh');
    expect(readyLabel(en, chest(now), now), 'Fresh');
    expect(
      readyLabel(en, chest(now.add(const Duration(hours: 30))), now),
      'fresh in 1 d 6 h',
    );
  });

  test('the figure draws every followed muscle, front or back', () {
    final drawn = {
      for (final side in BodySide.values)
        for (final shape in musclesOf(side)) shape.muscle,
    };
    expect(drawn, recoveryMuscles.toSet());
  });

  test('the colour runs from red over amber to the accent', () {
    final c = AppPalette.light;
    expect(freshnessColor(c, 0), c.rd);
    expect(freshnessColor(c, 1), c.ac);
    expect(freshnessColor(c, 0.4), c.am);
    expect(freshnessColor(c, 2), c.ac);
    expect(freshnessColor(c, -1), c.rd);
  });
}
