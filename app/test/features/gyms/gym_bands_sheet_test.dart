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
  Future<List<GymWeights?>> open(
    WidgetTester tester,
    GymWeights weights,
  ) async {
    final result = <GymWeights?>[];
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result.add(
                await showGymWeightsSheet(
                  context,
                  kind: WeightKind.bands,
                  weights: weights,
                  unit: WeightUnit.kg,
                  settings: const PlatesConfig(),
                ),
              ),
              child: const Text('Open'),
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

  testWidgets('none listed: start from a common set, then Done', (
    tester,
  ) async {
    final result = await open(tester, GymWeights.unsaid);
    expect(find.text('Resistance bands'), findsOneWidget);
    expect(find.textContaining('No bands listed'), findsOneWidget);
    await tester.tap(find.byKey(const Key('gym_bands_power')));
    await tester.pumpAndSettle();
    expect(find.text('Red'), findsOneWidget);
    expect(find.text('7–16 kg'), findsOneWidget);
    await done(tester);
    expect(result.single?.bandList, bandStarter(BandStarter.powerBands));
  });

  testWidgets('a band is named, given a range and a count', (tester) async {
    final result = await open(
      tester,
      const GymWeights(bands: [GymBand(color: '#D94141')]),
    );
    await tester.tap(find.text('Red'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('gym_band_name')), 'Light');
    await tester.enterText(find.byKey(const Key('gym_band_from')), '7');
    await tester.enterText(find.byKey(const Key('gym_band_to')), '16');
    await tester.tap(find.byKey(const ValueKey('gym_band_count_plus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gym_band_done')));
    await tester.pumpAndSettle();
    expect(find.text('Light'), findsOneWidget);
    await done(tester);
    expect(
      result.single?.bandList.single,
      const GymBand(
        color: '#D94141',
        name: 'Light',
        minKg: 7,
        maxKg: 16,
        count: 2,
      ),
    );
  });

  testWidgets('Clear the list leaves the bands unknown', (tester) async {
    final result = await open(
      tester,
      const GymWeights(bands: [GymBand(color: '#D94141')]),
    );
    await tester.tap(find.byKey(const Key('gym_weights_usual')));
    await tester.pumpAndSettle();
    await done(tester);
    expect(result.single?.bands, isNull);
  });
}
