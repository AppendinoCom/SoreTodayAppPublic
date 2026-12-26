import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/settings/choice_tile.dart';
import 'package:soretoday/features/settings/settings_widgets.dart';

import '../../support/test_database.dart';
import 'settings_harness.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<SettingsHarness> open(WidgetTester tester) async {
    final harness = SettingsHarness(tester, db);
    await harness.pump();
    return harness;
  }

  testWidgets('every group of settings is there', (tester) async {
    final harness = await open(tester);
    for (final group in [
      'Appearance',
      'Units',
      'Rest timer',
      'Workout',
      'Plates calculator',
      'Program',
      'Data',
      'Account',
      'About',
    ]) {
      await harness.reveal(find.text(group));
    }
    // A build without a server of its own keeps the data on this phone
    // and offers the choice (ADR 0003); the version comes from the build.
    await harness.reveal(find.text('Where your data lives'));
    expect(find.text('This device only'), findsOneWidget);
    expect(find.text('Sign in with Apple'), findsNothing);
    await harness.reveal(find.text('1.2.3 (45)'));
    expect(find.text('1.2.3 (45)'), findsOneWidget);
  });

  testWidgets('the theme is picked in place', (tester) async {
    final harness = await open(tester);
    await harness.reveal(find.text('Dark'));
    BuildContext screen() => tester.element(find.text('Appearance'));
    expect(Theme.of(screen()).brightness, Brightness.light);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(Theme.of(screen()).brightness, Brightness.dark);
    expect((await harness.storedSettings())[AppPrefs.keyThemeMode], 'dark');
  });

  testWidgets('the unit is switched and shown where weights are', (
    tester,
  ) async {
    final harness = await open(tester);
    await harness.reveal(find.text('Bars and plates'));
    expect(find.text('20 kg bar · 7 plates'), findsOneWidget);

    await harness.reveal(find.text('Pounds (lb)'));
    await tester.tap(find.text('Pounds (lb)'));
    await tester.pumpAndSettle();
    expect((await harness.storedSettings())[AppPrefs.keyWeightUnit], 'lb');
    await harness.reveal(find.text('Bars and plates'));
    expect(find.text('44.1 lb bar · 7 plates'), findsOneWidget);
  });

  testWidgets('the step of suggested weights is picked in the lifter\'s '
      'unit', (tester) async {
    final harness = await open(tester);
    await harness.reveal(find.text('Suggested weight step'));
    expect(find.text('Automatic'), findsOneWidget);

    await harness.reveal(find.text('1 kg'));
    await tester.tap(find.text('1 kg'));
    await tester.pumpAndSettle();
    expect((await harness.storedSettings())[AppPrefs.keyWeightStep], 'whole');

    await harness.reveal(find.text('Pounds (lb)'));
    await tester.tap(find.text('Pounds (lb)'));
    await tester.pumpAndSettle();
    await harness.reveal(find.text('2.5 lb'));
    expect(find.text('2.5 lb'), findsWidgets);
  });

  testWidgets('the timer is set up, and its details wait while it is off', (
    tester,
  ) async {
    final harness = await open(tester);
    await harness.reveal(find.text('Vibration'));
    expect(
      find.text('A card that shrinks to a circle after 15 seconds.'),
      findsOneWidget,
    );

    await harness.tap(find.text('Mini'));
    await harness.tap(find.text('End'));
    await harness.tap(find.text('Vibration'));
    expect(find.text('A small circle in the corner.'), findsOneWidget);
    expect(find.text('One beep when the rest is over.'), findsOneWidget);
    var stored = await harness.storedSettings();
    expect(stored[AppPrefs.keyTimerStyle], 'mini');
    expect(stored[AppPrefs.keyTimerBeep], 'end');
    expect(stored[AppPrefs.keyTimerVibration], isFalse);

    await harness.tap(find.text('Starts by itself when you log a set.'));
    expect(find.text('Off. It never starts by itself.'), findsOneWidget);
    stored = await harness.storedSettings();
    expect(stored[AppPrefs.keyTimerEnabled], isFalse);

    // A dimmed detail takes no taps.
    await harness.reveal(find.text('Card'));
    await tester.tap(find.text('Card'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect((await harness.storedSettings())[AppPrefs.keyTimerStyle], 'mini');
  });

  testWidgets('lowering other audio is offered only while the timer sounds', (
    tester,
  ) async {
    final harness = await open(tester);
    await harness.reveal(find.text('Lower other audio'));
    expect(
      find.text('Turns music or podcasts down while the timer beeps.'),
      findsOneWidget,
    );
    expect(
      (await harness.storedSettings())[AppPrefs.keyTimerLowersAudio],
      isNull,
    );

    await harness.tap(find.text('Lower other audio'));
    expect(
      (await harness.storedSettings())[AppPrefs.keyTimerLowersAudio],
      isTrue,
    );

    // The timer's Off; the Wellness row further down also says Off.
    final off = find.descendant(
      of: find.byType(ChoiceTile<TimerBeep>),
      matching: find.text('Off'),
    );
    await harness.reveal(off);
    await harness.tap(off);
    expect((await harness.storedSettings())[AppPrefs.keyTimerBeep], 'off');
    expect(find.text('Lower other audio'), findsNothing);
  });

  testWidgets('the switches of the workout and the program are saved', (
    tester,
  ) async {
    final harness = await open(tester);
    for (final title in [
      'Extra sets',
      'Progress tips',
      'Plates calculator',
      'Weekly schedule',
    ]) {
      final row = find.widgetWithText(SwitchTile, title);
      await harness.reveal(row);
      await tester.tap(row);
      await tester.pumpAndSettle();
    }
    final stored = await harness.storedSettings();
    expect(stored[AppPrefs.keyAllowExtraSets], isTrue);
    expect(stored[AppPrefs.keyShowProgressTips], isFalse);
    expect(stored[AppPrefs.keyShowPlatesCalculator], isFalse);
    expect(stored[AppPrefs.keyShowSchedule], isFalse);
  });

  group('bars and plates', () {
    Future<SettingsHarness> openPlates(WidgetTester tester) async {
      final harness = await open(tester);
      await harness.reveal(find.text('Bars and plates'));
      await tester.tap(find.text('Bars and plates'));
      await tester.pumpAndSettle();
      return harness;
    }

    Future<PlatesConfig> stored(SettingsHarness harness) async =>
        AppPrefs.fromMap(await harness.storedSettings()).plates;

    Finder field(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(TextField),
    );

    testWidgets('a bar is typed over and saved', (tester) async {
      final harness = await openPlates(tester);
      expect(
        find.text('Everything here is in kg. You change the unit in Settings.'),
        findsOneWidget,
      );
      await tester.enterText(field('plates_bar'), '15');
      await tester.enterText(field('plates_dumbbell'), '2,25');
      await tester.enterText(field('plates_other_bar'), '10');
      await tester.pumpAndSettle();
      final plates = await stored(harness);
      expect(plates.barWeight, 15);
      expect(plates.dumbbellHandleWeight, 2.25);
      expect(plates.otherBarWeight, 10);

      // Half-typed text is not a weight yet and changes nothing.
      await tester.enterText(field('plates_bar'), '');
      await tester.pumpAndSettle();
      expect((await stored(harness)).barWeight, 15);
    });

    testWidgets('the status bar stays readable on the page and after it', (
      tester,
    ) async {
      await openPlates(tester);
      // Dark icons on the light background.
      expect(SystemChrome.latestStyle!.statusBarBrightness, Brightness.light);
      expect(
        SystemChrome.latestStyle!.statusBarIconBrightness,
        Brightness.dark,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(SystemChrome.latestStyle!.statusBarBrightness, Brightness.light);
    });

    testWidgets('plates are added in order and tapped away', (tester) async {
      final harness = await openPlates(tester);
      await tester.enterText(field('plates_new'), '0.5');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('0.5 kg'), findsOneWidget);
      expect((await stored(harness)).plates, [
        25,
        20,
        15,
        10,
        5,
        2.5,
        1.25,
        0.5,
      ]);

      await tester.tap(find.text('25 kg'));
      await tester.pumpAndSettle();
      expect(find.text('25 kg'), findsNothing);
      expect((await stored(harness)).plates.first, 20);
    });

    testWidgets('a plate that is no weight or is there already is refused', (
      tester,
    ) async {
      final harness = await openPlates(tester);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a weight above zero.'), findsOneWidget);

      await tester.enterText(field('plates_new'), '20');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('This plate is already in the list.'), findsOneWidget);
      expect((await stored(harness)).plates, hasLength(7));
    });

    testWidgets('the last plate stays, and the defaults come back', (
      tester,
    ) async {
      final harness = await openPlates(tester);
      for (final plate in ['25', '20', '15', '10', '5', '2.5']) {
        await tester.tap(find.text('$plate kg'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('1.25 kg'));
      await tester.pumpAndSettle();
      expect((await stored(harness)).plates, [1.25]);

      await tester.enterText(field('plates_bar'), '10');
      await tester.tap(find.text('Restore defaults'));
      await tester.pumpAndSettle();
      final plates = await stored(harness);
      expect(plates.barWeight, 20);
      expect(plates.plates, const PlatesConfig().plates);
      expect(find.text('25 kg'), findsOneWidget);
    });

    testWidgets('in pounds the page shows and takes pounds', (tester) async {
      final harness = await open(tester);
      await harness.reveal(find.text('Pounds (lb)'));
      await tester.tap(find.text('Pounds (lb)'));
      await tester.pumpAndSettle();
      await harness.reveal(find.text('Bars and plates'));
      await tester.tap(find.text('Bars and plates'));
      await tester.pumpAndSettle();

      expect(find.text('55.1 lb'), findsOneWidget);
      await tester.enterText(field('plates_bar'), '45');
      await tester.enterText(field('plates_new'), '45');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      final plates = await stored(harness);
      expect(plates.barWeight, closeTo(20.41, 0.01));
      expect(plates.plates.first, 25);
      expect(plates.plates[1], closeTo(20.41, 0.01));
      expect(find.text('45 lb'), findsOneWidget);

      // What reads the same as a plate of the list is that plate.
      await tester.enterText(field('plates_new'), '44.1');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('This plate is already in the list.'), findsOneWidget);
    });
  });
}
