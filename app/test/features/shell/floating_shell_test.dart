import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/features/settings/about_sections.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/features/shell/shell_modals.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';
import '../../support/under_bars.dart';

/// The floating glass tab bar and the room the tabs keep for it.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  /// A phone with a notch and a home indicator, as iPhone 13 mini.
  Future<void> pumpPhone(WidgetTester tester) async {
    await pumpApp(tester, db);
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.padding = const FakeViewPadding(top: 150, bottom: 102);
    await tester.pumpAndSettle();
  }

  Rect capsule(WidgetTester tester) => tester.getRect(
    find.descendant(
      of: find.byType(FloatingTabBar),
      matching: find.byType(GlassSurface),
    ),
  );

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(textIn<FloatingTabBar>(label));
    await tester.pumpAndSettle();
  }

  testWidgets('the bar floats clear of the edges and the content runs '
      'on beneath it', (tester) async {
    await pumpPhone(tester);
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final bar = capsule(tester);
    expect(bar.left, FloatingTabBar.sideMargin);
    expect(bar.right, screen.width - FloatingTabBar.sideMargin);
    expect(bar.bottom, lessThan(screen.height));
    expect(bar.height, FloatingTabBar.height);
    final list = tester.getRect(find.byKey(const ValueKey('today_list')));
    expect(list.bottom, screen.height);
  });

  testWidgets('tapping a tab selects it, and says so to screen readers', (
    tester,
  ) async {
    await pumpPhone(tester);
    final handle = tester.ensureSemantics();
    for (final (index, label) in [
      'Today',
      'Workouts',
      'Progress',
      'Profile',
    ].indexed) {
      await tapTab(tester, label);
      expect(
        tester
            .widget<FloatingTabBar>(find.byType(FloatingTabBar))
            .selectedIndex,
        index,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(label).last),
        matchesSemantics(
          label: label,
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
    }
    handle.dispose();
  });

  testWidgets('the last item of a long tab scrolls clear of the bar', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapTab(tester, 'Profile');
    await scrollClear(
      tester,
      find.byType(AboutSection),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -4000),
      4000,
    );
    await tester.pumpAndSettle();
    final last = tester.getRect(find.byType(AboutSection));
    expect(last.bottom, lessThanOrEqualTo(capsule(tester).top));
  });

  testWidgets('scrolled, a tab shows its title small in a glass bar', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tapTab(tester, 'Profile');
    double titleOpacity() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byKey(const Key('tab_inline_title')),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(titleOpacity(), 0);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(titleOpacity(), 1);
  });

  testWidgets('a sheet opened in a tab is counted until it closes', (
    tester,
  ) async {
    final modals = ShellModals();
    addTearDown(modals.dispose);
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [modals.observer()],
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => const SizedBox(height: 100),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(modals.value, 1);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(modals.value, 0);
  });

  group('glass level', () {
    test('blurs on iOS, frosts on Android, turns solid for contrast', () {
      expect(
        glassLevelFor(platform: TargetPlatform.iOS, highContrast: false),
        GlassLevel.blurred,
      );
      expect(
        glassLevelFor(platform: TargetPlatform.android, highContrast: false),
        GlassLevel.frosted,
      );
      expect(
        glassLevelFor(platform: TargetPlatform.iOS, highContrast: true),
        GlassLevel.solid,
      );
    });
  });

  group('bottom gap', () {
    test('iOS reaches into the home indicator inset, Android does not', () {
      expect(floatingBottomGap(34, TargetPlatform.iOS), 16);
      expect(floatingBottomGap(48, TargetPlatform.android), 48);
      expect(floatingBottomGap(0, TargetPlatform.iOS), 12);
    });
  });
}
