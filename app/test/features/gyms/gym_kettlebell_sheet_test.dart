import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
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

  testWidgets('ticked but no weights: the usual set, one of each', (
    tester,
  ) async {
    final result = await open(
      tester,
      GymWeights.unsaid,
      kind: WeightKind.kettlebells,
    );
    // Kettlebells open in Pick each, every usual weight ticked at x1.
    expect(
      find.byKey(const Key('gym_weight_kettlebells_16.0')),
      findsOneWidget,
    );
    final plus = find.byKey(const ValueKey('gym_weight_count_16.0_plus'));
    await tester.ensureVisible(plus);
    expect(
      find.byKey(const ValueKey('gym_weight_count_16.0_value')),
      findsOneWidget,
    );
    await tester.tap(plus);
    await tester.pumpAndSettle();
    expect(find.text('×2'), findsOneWidget);
    await done(tester);
    final weights = result.single!;
    expect(weights.kettlebells, GymWeights.usualKettlebells);
    expect(weights.kettlebellCounts, {16.0: 2});
    expect(weights.kettlebellsWith(2), [16]);
  });

  testWidgets('a count steps between one and ten', (tester) async {
    final result = await open(
      tester,
      GymWeights(kettlebells: const [8, 12], kettlebellCounts: {8.0: 2}),
      kind: WeightKind.kettlebells,
    );
    final minus = find.byKey(const ValueKey('gym_weight_count_8.0_minus'));
    await tester.ensureVisible(minus);
    await tester.tap(minus);
    await tester.pumpAndSettle();
    // Unticked weights carry no count.
    expect(find.byKey(const Key('gym_weight_count_10.0')), findsNothing);
    await done(tester);
    expect(result.single?.kettlebellCounts, isEmpty);
    expect(result.single?.kettlebells, [8, 12]);
  });

  testWidgets('a weight the usual ones lack is typed in', (tester) async {
    final result = await open(
      tester,
      GymWeights(kettlebells: const [8], kettlebellCounts: const {}),
      kind: WeightKind.kettlebells,
    );
    final field = find.byKey(const ValueKey('gym_weight_typed_field'));
    await tester.ensureVisible(field);
    await tester.enterText(field, '17.5');
    await tester.tap(find.byKey(const ValueKey('gym_weight_typed_add')));
    await tester.pumpAndSettle();
    expect(find.text('17.5 kg'), findsOneWidget);
    await done(tester);
    expect(result.single?.kettlebells, [8, 17.5]);
  });

  testWidgets('pounds are typed in pounds and kept in kilograms', (
    tester,
  ) async {
    final result = await open(
      tester,
      GymWeights(kettlebells: const [16], kettlebellCounts: const {}),
      kind: WeightKind.kettlebells,
      unit: WeightUnit.lb,
    );
    final field = find.byKey(const ValueKey('gym_weight_typed_field'));
    await tester.ensureVisible(field);
    await tester.enterText(field, '35');
    await tester.tap(find.byKey(const ValueKey('gym_weight_typed_add')));
    await tester.pumpAndSettle();
    await done(tester);
    expect(result.single?.kettlebells?.first, closeTo(15.876, 0.001));
  });

  testWidgets('a range says how many of each under it', (tester) async {
    final result = await open(
      tester,
      GymWeights(
        kettlebells: const [8, 12, 16, 20],
        kettlebellCounts: const {},
      ),
      kind: WeightKind.kettlebells,
    );
    await tester.tap(find.text('Range'));
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('gym_weight_count_row_12.0_plus'));
    await tester.ensureVisible(row);
    expect(find.text('How many of each'), findsOneWidget);
    expect(find.text('4 kettlebells'), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    // The preview counts bells, not weights.
    expect(find.text('5 kettlebells'), findsOneWidget);
    await done(tester);
    expect(result.single?.kettlebellCounts, {12.0: 2});
  });

  testWidgets('the usual set forgets the counts', (tester) async {
    final result = await open(
      tester,
      GymWeights(kettlebells: const [8], kettlebellCounts: {8.0: 2}),
      kind: WeightKind.kettlebells,
    );
    await tester.tap(find.byKey(const Key('gym_weights_usual')));
    await tester.pumpAndSettle();
    await done(tester);
    expect(result.single?.kettlebells, isNull);
    expect(result.single?.kettlebellCounts, isNull);
  });

  testWidgets('the summary counts the kettlebells', (tester) async {
    late String text;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            text = weightKindSummary(
              AppLocalizations.of(context),
              WeightUnit.kg,
              GymWeights(
                kettlebells: const [8, 12, 16, 24],
                kettlebellCounts: {8.0: 2, 16.0: 2},
              ),
              WeightKind.kettlebells,
              const PlatesConfig(),
            );
            return const SizedBox();
          },
        ),
      ),
    );
    expect(text, '4 weights · 8 kg–24 kg · 6 kettlebells');
  });
}
