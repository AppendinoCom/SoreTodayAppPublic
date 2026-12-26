import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/common/shrink_text.dart';

void main() {
  testWidgets('a long label shrinks to its place, a short one does not', (
    tester,
  ) async {
    Future<double> shownWidth(String text) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: SizedBox(width: 60, child: ShrinkText(text))),
        ),
      );
      return tester.getRect(find.text(text)).width;
    }

    expect(
      await shownWidth('Mittlerer Rücken'),
      moreOrLessEquals(60, epsilon: 0.5),
    );
    expect(await shownWidth('A'), lessThan(60));
    expect(tester.takeException(), isNull);
  });
}
