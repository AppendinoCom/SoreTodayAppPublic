import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';

/// Every tab opens at the top of its page after a switch.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedFixture(db);
    await SettingsRepository(db).put(AppFocus.key, AppFocus.wellness.name);
  });
  tearDown(() => db.close());

  Finder tab(String label) => find.descendant(
    of: find.byType(FloatingTabBar),
    matching: find.text(label),
  );

  List<double> offsets(WidgetTester tester) => [
    for (final s in tester.stateList<ScrollableState>(find.byType(Scrollable)))
      if (axisDirectionToAxis(s.axisDirection) == Axis.vertical &&
          s.position.hasPixels)
        s.position.pixels,
  ];

  testWidgets('each tab shows its top after a switch', (tester) async {
    await pumpApp(tester, db);
    for (final label in ['Today', 'Wellness', 'Profile']) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(Scrollable).hitTestable().first,
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      final other = label == 'Today' ? 'Profile' : 'Today';
      await tester.tap(tab(other));
      await tester.pumpAndSettle();
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      expect(offsets(tester).every((o) => o == 0), isTrue, reason: label);
    }
  });
}
