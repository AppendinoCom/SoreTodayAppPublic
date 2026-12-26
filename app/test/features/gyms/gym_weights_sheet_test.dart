import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/features/gyms/gym_weights_logic.dart';
import 'package:soretoday/features/gyms/gym_weights_sheet.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  /// Opens the sheet over [weights]; what Done gives back lands in the
  /// returned holder.
  Future<List<GymWeights?>> open(
    WidgetTester tester,
    GymWeights weights, {
    WeightKind kind = WeightKind.dumbbells,
    WeightUnit unit = WeightUnit.kg,
    double textScale = 1,
  }) async {
    final result = <GymWeights?>[];
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => result.add(
                  await showGymWeightsSheet(
                    context,
                    kind: kind,
                    weights: weights,
                    unit: unit,
                    settings: const PlatesConfig(),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return result;
  }

  Future<void> done(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('gym_weights_done')));
    await tester.pumpAndSettle();
  }

  test('a mostly even set opens as a range, a scattered one as a list', () {
    expect(
      defaultWeightListMode([for (var kg = 2.0; kg <= 40; kg += 2) kg]),
      WeightListMode.range,
    );
    expect(
      defaultWeightListMode(GymWeights.usualDumbbells),
      WeightListMode.pickEach,
    );
    expect(defaultWeightListMode([1, 3, 7]), WeightListMode.pickEach);
  });

  testWidgets('an irregular set comes back exactly after switching views', (
    tester,
  ) async {
    const irregular = GymWeights(dumbbells: [1, 3, 4, 9, 22.5, 23]);
    final result = await open(tester, irregular);
    expect(find.byKey(const Key('gym_weight_dumbbells_22.5')), findsOneWidget);
    await tester.tap(find.text('Range'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('range_preview')), findsOneWidget);
    await tester.tap(find.text('Pick each'));
    await tester.pumpAndSettle();
    await done(tester);
    expect(result.single?.dumbbells, irregular.dumbbells);
  });

  testWidgets('a range with an odd weight, and a new heaviest', (tester) async {
    final even = GymWeights(
      dumbbells: [for (var kg = 2.0; kg <= 20; kg += 2) kg, 5.5],
    );
    final result = await open(tester, even);
    expect(find.text('10 pairs'), findsNothing);
    expect(find.text('11 pairs'), findsOneWidget);
    expect(find.text('5.5 kg'), findsOneWidget);
    await tester.tap(find.byKey(const Key('range_heaviest')));
    await tester.pumpAndSettle();
    final scroll = find.descendant(
      of: find.byType(BottomSheet).last,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('24 kg'),
      100,
      scrollable: scroll,
    );
    await tester.tap(find.text('24 kg'));
    await tester.pumpAndSettle();
    await done(tester);
    expect(
      result.single?.dumbbells,
      [for (var kg = 2.0; kg <= 24; kg += 2) kg, 5.5]..sort(),
    );
  });

  testWidgets('pounds kept in kilograms come back to the gram', (tester) async {
    final pounds = GymWeights(
      dumbbells: GymWeights.dumbbellChoicesLb.sublist(3, 15),
    );
    final result = await open(tester, pounds, unit: WeightUnit.lb);
    await tester.tap(find.text('Pick each'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Range'));
    await tester.pumpAndSettle();
    await done(tester);
    expect(result.single?.dumbbells, pounds.dumbbells);
  });

  testWidgets('a weight is ticked off one by one', (tester) async {
    const few = GymWeights(kettlebells: [8, 12, 24]);
    final result = await open(tester, few, kind: WeightKind.kettlebells);
    await tester.ensureVisible(
      find.byKey(const Key('gym_weight_kettlebells_12.0')),
    );
    await tester.tap(find.byKey(const Key('gym_weight_kettlebells_12.0')));
    await tester.pumpAndSettle();
    await done(tester);
    expect(result.single?.kettlebells, [8, 24]);
  });

  testWidgets('plate sizes are ticked in a list', (tester) async {
    final result = await open(
      tester,
      const GymWeights(plates: PlatesConfig(plates: [20, 10])),
      kind: WeightKind.plates,
    );
    await tester.ensureVisible(find.byKey(const Key('gym_plate_5.0')));
    await tester.tap(find.byKey(const Key('gym_plate_5.0')));
    await tester.pumpAndSettle();
    await done(tester);
    expect(result.single?.plates?.plates, containsAll(<double>[20, 10, 5]));
  });

  testWidgets('works at the largest text', (tester) async {
    await open(
      tester,
      GymWeights(dumbbells: [for (var kg = 2.0; kg <= 20; kg += 2) kg]),
      textScale: 3.1,
    );
    expect(tester.takeException(), isNull);
  });
}
