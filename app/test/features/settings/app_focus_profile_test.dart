import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/prefs_provider.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/settings/settings_screen.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/features/shell/workout_in_progress_bar.dart';
import 'package:soretoday/features/today/today_screen.dart';

import '../../support/test_database.dart';
import 'settings_harness.dart';

const _row = Key('settings_app_focus');
const _switch = Key('focus_switch');
const _workoutsCard = Key('focus_card_workouts');

/// Profile in each focus and the switch between them (docs/APP_FOCUS.md
/// part 5): the App focus row, the sheet, the confirmation, the refusal
/// while a workout runs, *Keep the Wellness tab*, and the sections each
/// focus shows.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> store(Map<String, Object?> settings) async {
    for (final entry in settings.entries) {
      await SettingsRepository(db).put(entry.key, entry.value);
    }
  }

  List<String> tabs(WidgetTester tester) => [
    for (final tab
        in tester.widget<FloatingTabBar>(find.byType(FloatingTabBar)).tabs)
      tab.label,
  ];

  Future<SettingsHarness> profile(
    WidgetTester tester, {
    String? running,
  }) async {
    final harness = SettingsHarness(
      tester,
      db,
      overrides: [
        workoutInProgressIdProvider.overrideWith(
          (ref) => Stream.value(running),
        ),
      ],
    );
    await harness.pump();
    return harness;
  }

  Future<void> openSheet(SettingsHarness harness) async {
    await harness.tap(find.byKey(_row));
    expect(find.byKey(const Key('focus_sheet')), findsOneWidget);
  }

  FilledButton switchButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byKey(_switch));

  Future<void> tapInSheet(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  bool shown(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;

  /// Whether Profile has the row [key] anywhere down its list: scrolls
  /// from the top to the end looking for it.
  Future<bool> profileHas(WidgetTester tester, String key) async {
    final list = find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final position = tester.state<ScrollableState>(list).position;
    position.jumpTo(0);
    await tester.pump();
    while (!shown(key) && position.pixels < position.maxScrollExtent) {
      position.jumpTo(position.pixels + 300);
      await tester.pump();
    }
    return shown(key);
  }

  group('the App focus row (K1, P1)', () {
    testWidgets('sits under Account and names the outcome', (tester) async {
      final harness = await profile(tester);
      await harness.reveal(find.byKey(_row));
      expect(
        find.descendant(of: find.byKey(_row), matching: find.text('Workouts')),
        findsOneWidget,
      );
      final account = tester.getTopLeft(find.text('Account').first).dy;
      expect(tester.getTopLeft(find.byKey(_row)).dy, greaterThan(account));
    });

    testWidgets('Workouts + Wellness and Wellness by name', (tester) async {
      await store({WellnessPrefs.keyEnabled: true});
      final harness = await profile(tester);
      await harness.reveal(find.byKey(_row));
      expect(find.text('Workouts + Wellness'), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(SettingsScreen)),
      );
      await container
          .read(prefsProvider.notifier)
          .set(AppFocus.key, 'wellness');
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byKey(_row), matching: find.text('Wellness')),
        findsOneWidget,
      );
    });
  });

  group('the sheet (P2)', () {
    testWidgets('marks the current focus; Switch waits for a change', (
      tester,
    ) async {
      final harness = await profile(tester);
      await openSheet(harness);
      expect(find.text('Current'), findsOneWidget);
      expect(find.text('Also track sleep and recovery'), findsOneWidget);
      expect(switchButton(tester).onPressed, isNull);

      await tapInSheet(tester, find.byKey(const Key('focus_wellness_switch')));
      expect(switchButton(tester).onPressed, isNotNull);
    });

    testWidgets('the Wellness switch under Workouts turns the tab on', (
      tester,
    ) async {
      final harness = await profile(tester);
      await openSheet(harness);
      await tapInSheet(tester, find.byKey(const Key('focus_wellness_switch')));
      await tapInSheet(tester, find.byKey(_switch));
      expect(find.byKey(const Key('focus_confirm')), findsNothing);
      final stored = await harness.storedSettings();
      expect(stored[WellnessPrefs.keyEnabled], isTrue);
      expect(stored[AppFocus.key], 'workouts');
      expect(tabs(tester), contains('Wellness'));
    });
  });

  group('into Wellness focus', () {
    testWidgets('asks first and says nothing is deleted (P3)', (tester) async {
      final harness = await profile(tester);
      await openSheet(harness);
      await tapInSheet(tester, find.byKey(const Key('focus_card_wellness')));
      await tapInSheet(tester, find.byKey(_switch));
      expect(find.text('Switch to Wellness?'), findsOneWidget);
      expect(find.text('Nothing is deleted.'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect((await harness.storedSettings())[AppFocus.key], isNull);
      expect(tabs(tester), hasLength(4));

      await tapInSheet(tester, find.byKey(_switch));
      await tester.tap(find.byKey(const Key('focus_confirm_switch')));
      await tester.pumpAndSettle();
      final stored = await harness.storedSettings();
      expect(stored[AppFocus.key], 'wellness');
      expect(stored[WellnessPrefs.keyEnabled], isTrue);
      expect(tabs(tester), ['Today', 'Wellness', 'Profile']);
      // Still on Profile, the tab the switch was made on.
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byKey(const Key('focus_sheet')), findsNothing);
    });

    testWidgets('is refused while a workout is in progress (P5)', (
      tester,
    ) async {
      final harness = await profile(tester, running: 'w-open');
      await openSheet(harness);
      await tapInSheet(tester, find.byKey(const Key('focus_card_wellness')));
      await tapInSheet(tester, find.byKey(_switch));
      expect(find.text('A workout is in progress'), findsOneWidget);
      expect(find.text('Open workout'), findsOneWidget);
      expect(find.byKey(const Key('focus_confirm')), findsNothing);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect((await harness.storedSettings())[AppFocus.key], isNull);
      expect(find.byKey(const Key('focus_sheet')), findsOneWidget);
    });
  });

  group('back to Workouts focus (P4)', () {
    setUp(() => store({AppFocus.key: 'wellness'}));

    testWidgets('keeps the Wellness tab by default, with no dialog', (
      tester,
    ) async {
      final harness = await profile(tester, running: 'w-open');
      await openSheet(harness);
      await tapInSheet(tester, find.byKey(_workoutsCard));
      expect(find.text('Keep the Wellness tab'), findsOneWidget);
      expect(
        tester
            .widget<Switch>(find.byKey(const Key('focus_wellness_switch')))
            .value,
        isTrue,
      );
      await tapInSheet(tester, find.byKey(_switch));
      expect(find.byType(AlertDialog), findsNothing);
      final stored = await harness.storedSettings();
      expect(stored[AppFocus.key], 'workouts');
      expect(stored[WellnessPrefs.keyEnabled], isTrue);
      expect(tabs(tester), [
        'Today',
        'Workouts',
        'Progress',
        'Wellness',
        'Profile',
      ]);
    });

    testWidgets('turned off, the Wellness tab goes too', (tester) async {
      final harness = await profile(tester);
      await openSheet(harness);
      await tapInSheet(tester, find.byKey(_workoutsCard));
      await tapInSheet(tester, find.byKey(const Key('focus_wellness_switch')));
      await tapInSheet(tester, find.byKey(_switch));
      expect(
        (await harness.storedSettings())[WellnessPrefs.keyEnabled],
        isFalse,
      );
      expect(tabs(tester), ['Today', 'Workouts', 'Progress', 'Profile']);
    });
  });

  group('the Profile sections of each outcome (5.2)', () {
    Future<void> expectWorkoutRows(SettingsHarness harness) async {
      for (final key in [
        'settings_training_profile',
        'settings_week_plan',
        'settings_wellness',
        'data_import_foreign',
        'settings_heart_source',
        'settings_track_effort',
      ]) {
        expect(await profileHas(harness.tester, key), isTrue, reason: key);
      }
      expect(await profileHas(harness.tester, 'settings_body_weight'), isFalse);
    }

    testWidgets('Workouts: as before, plus the row', (tester) async {
      await expectWorkoutRows(await profile(tester));
    });

    testWidgets('Workouts + Wellness: as before, plus the row', (tester) async {
      await store({WellnessPrefs.keyEnabled: true});
      await expectWorkoutRows(await profile(tester));
    });

    testWidgets('Wellness: Body of its own, no workout settings', (
      tester,
    ) async {
      await store({AppFocus.key: 'wellness'});
      final harness = await profile(tester);
      for (final key in [
        'settings_app_focus',
        'settings_wellness',
        'settings_body_birth_year',
        'settings_body_weight',
        'data_export',
      ]) {
        expect(await profileHas(harness.tester, key), isTrue, reason: key);
      }
      for (final key in [
        'settings_training_profile',
        'settings_exercises',
        'settings_week_plan',
        'settings_keep_awake',
        'data_import_foreign',
        'settings_heart_source',
        'settings_track_effort',
      ]) {
        expect(await profileHas(harness.tester, key), isFalse, reason: key);
      }
      expect(find.text('Rest timer'), findsNothing);
    });
  });

  group('Profile → Wellness in Wellness focus (1.1)', () {
    testWidgets('the master switch is a line that opens the sheet', (
      tester,
    ) async {
      await store({AppFocus.key: 'wellness'});
      final harness = await profile(tester);
      await harness.tapRow('settings_wellness');
      expect(find.byKey(const Key('settings_wellness_master')), findsNothing);
      expect(find.byKey(const Key('settings_wellness_adjusts')), findsNothing);
      expect(find.text("Wellness is this app's focus"), findsOneWidget);
      await tester.tap(find.byKey(const Key('settings_wellness_focus_line')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('focus_sheet')), findsOneWidget);
    });
  });

  testWidgets('a tab that disappears lands on Today', (tester) async {
    await profile(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(FloatingTabBar),
        matching: find.text('Progress'),
      ),
    );
    await tester.pumpAndSettle();
    // As if the focus came in by sync from another device.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(FloatingTabBar)),
    );
    await container.read(prefsProvider.notifier).set(AppFocus.key, 'wellness');
    await tester.pumpAndSettle();
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(
      tester.widget<FloatingTabBar>(find.byType(FloatingTabBar)).selectedIndex,
      0,
    );
  });
}
