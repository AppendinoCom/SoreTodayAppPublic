import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/account/plan_manager_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/coaching/plan_manager.dart';
import 'package:soretoday/features/common/glass/glass_app_bar.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';

const _coach = PlanManager(
  memberId: 'coach-1',
  displayName: 'Dana',
  relationshipId: 'rel-1',
);

void main() {
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  // Bug 2026-12-21: the page read the room the bars take from above its
  // scaffold, so the coach's card sat under the title and back button.
  testWidgets('the Coach page starts below its title bar', (tester) async {
    await SettingsRepository(db).put(planManagerKey, _coach.toJson());
    await pumpApp(tester, db);
    GoRouter.of(tester.element(find.byType(FloatingTabBar))).push(coachRoute);
    await tester.pumpAndSettle();

    final bar = tester.getRect(find.byType(GlassAppBar));
    expect(tester.getTopLeft(find.text('Dana')).dy, greaterThan(bar.bottom));
    expect(find.byKey(const ValueKey('coach_end')), findsOneWidget);
  });
}
