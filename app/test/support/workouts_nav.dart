import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

/// Goes to [route] as a link would, from wherever the app is.
Future<void> goTo(WidgetTester tester, String route) async {
  GoRouter.of(tester.element(find.byType(FloatingTabBar))).go(route);
  await tester.pumpAndSettle();
}

/// The page of the program the lifter follows, over the Workouts tab.
Future<void> openProgramPage(WidgetTester tester) => goTo(tester, programRoute);

/// All of the lifter's routines, over the Workouts tab.
Future<void> openRoutinesPage(WidgetTester tester) =>
    goTo(tester, routinesRoute);

/// The log of past workouts.
Future<void> openHistory(WidgetTester tester) => goTo(tester, historyRoute);

/// The page of one Progress group (`strength`, `body` or `cardio`), over
/// the Progress overview.
Future<void> openProgressGroup(WidgetTester tester, String group) =>
    goTo(tester, '$progressRoute/$group');
