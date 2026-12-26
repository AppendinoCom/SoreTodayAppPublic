import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/exercises/exercise_filter_bar.dart';

void main() {
  testWidgets('a long label ends in an ellipsis and leaves the next pill in '
      'sight', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                MenuPill(
                  key: const Key('long'),
                  label: 'The Essentials Program (3x/week) · Cycle 1',
                  isActive: true,
                  maxLabelWidth: 196,
                  onTap: () {},
                ),
                const SizedBox(width: 8),
                MenuPill(
                  key: const Key('next'),
                  label: 'All weeks',
                  isActive: false,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final long = tester.getRect(find.byKey(const Key('long')));
    final next = tester.getRect(find.byKey(const Key('next')));
    expect(long.width, lessThanOrEqualTo(196 + 42));
    // The test font is wider than the app's: the next pill starts well
    // within the screen.
    expect(next.left, lessThan(393 * 0.7));
  });

  testWidgets('without a limit a pill is as wide as its label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: Center(
            child: MenuPill(
              label: 'All workouts',
              isActive: false,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byType(MenuPill)).width, lessThan(200));
  });
}
