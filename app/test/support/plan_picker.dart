import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/features/program/templates/plan_card.dart';

import 'free_app.dart';
import 'training_app.dart';
import 'workouts_nav.dart';

const planSearch = Key('plan_search');

/// The list of ready-made plans, over the Workouts tab.
Future<void> openPlanPicker(WidgetTester tester) =>
    goTo(tester, templatesRoute);

/// The ready-made plans on the way a lifter takes from the Workouts tab.
Future<void> openPlanPickerByTap(WidgetTester tester) async {
  await openTab(tester, 'Workouts');
  await tapOn(tester, find.byKey(const ValueKey('wk_ready_made')));
}

/// The card of the ready-made plan [name], once it is built.
Finder planCard(String name) => find.byWidgetPredicate(
  (widget) => widget is PlanCard && widget.offer.name == name,
);

Future<void> searchPlans(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(planSearch), query);
  await tester.pumpAndSettle();
}

/// Finds the ready-made plan [name] by its name and opens what is in it.
Future<void> openPlan(WidgetTester tester, String name) async {
  await searchPlans(tester, name);
  await tapOn(tester, planCard(name));
}
