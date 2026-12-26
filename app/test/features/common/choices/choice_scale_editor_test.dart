import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/choices/choice_presets.dart';
import 'package:soretoday/domain/model/choice_scale.dart';
import 'package:soretoday/features/common/choices/choice_scale_editor.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../../support/test_database.dart';

void main() {
  /// The editor over [initial]; what it gives back lands in the result.
  Future<ValueNotifier<ChoiceScale>> pumpEditor(
    WidgetTester tester, {
    ChoiceScale initial = const ChoiceScale(),
  }) async {
    final db = testDatabase();
    addTearDown(db.close);
    final scale = ValueNotifier(initial);
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: appTheme(Brightness.light),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ValueListenableBuilder(
                valueListenable: scale,
                builder: (context, value, _) => ChoiceScaleEditor(
                  scale: value,
                  onChanged: (next) => scale.value = next,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return scale;
  }

  Future<void> add(WidgetTester tester, String label) async {
    await tester.enterText(find.byKey(const ValueKey('choice.new')), label);
    await tester.tap(find.byTooltip('Add value'));
    await tester.pumpAndSettle();
  }

  testWidgets('values are added, coloured, renamed, removed and turned', (
    tester,
  ) async {
    final scale = await pumpEditor(tester);
    expect(find.text('Add the values you pick from, in order.'), findsOne);
    await add(tester, 'Green');
    await add(tester, 'Blue');
    expect(scale.value.values.map((v) => v.label), ['Green', 'Blue']);

    await tester.tap(find.byTooltip('Colour of Green'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('swatch.#3E9B4F')));
    await tester.pumpAndSettle();
    expect(scale.value.values.first.color, '#3E9B4F');

    await tester.enterText(find.widgetWithText(TextField, 'Blue'), 'Blue band');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(scale.value.values.last.label, 'Blue band');
    expect(scale.value.indexOf('Blue'), 1);

    await tester.tap(find.text('Easier'));
    await tester.pumpAndSettle();
    expect(scale.value.direction, ScaleDirection.easier);

    await tester.tap(find.byTooltip('Remove Green'));
    await tester.pumpAndSettle();
    expect(scale.value.values.map((v) => v.label), ['Blue band']);
  });

  testWidgets('a built-in list is picked, and the list is saved by name', (
    tester,
  ) async {
    final scale = await pumpEditor(tester);
    await tester.tap(find.text('Use a list'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assistance bands (colours)'));
    await tester.pumpAndSettle();
    expect(scale.value.values.first.label, 'Yellow');
    expect(scale.value.direction, ScaleDirection.easier);

    await tester.tap(find.text('Save list'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('choice.saveName')),
      'My bands',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ChoiceScaleEditor)),
    );
    final stored = await SettingsRepository(container.read(databaseProvider))
        .all();
    expect(savedScalesOf(stored[savedScalesKey]).single.name, 'My bands');

    await tester.tap(find.text('Use a list'));
    await tester.pumpAndSettle();
    expect(find.text('My bands'), findsOneWidget);
  });
}
