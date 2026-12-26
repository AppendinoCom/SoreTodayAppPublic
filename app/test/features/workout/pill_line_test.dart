import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/workout/workout_widgets.dart';

Future<void> _pump(WidgetTester tester, String first, String second) =>
    tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 340,
              child: PillLine(
                children: [
                  for (final label in [first, second])
                    ActionPill(
                      label: label,
                      icon: Icons.skip_next_rounded,
                      onTap: () {},
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

bool _isCut(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label)).didExceedMaxLines;

void main() {
  testWidgets('a short pill leaves its room to a long one', (tester) async {
    await _pump(tester, '2:30', 'Skip exercise');
    expect(_isCut(tester, 'Skip exercise'), isFalse);
    final (rest, skip) = (find.text('2:30'), find.text('Skip exercise'));
    expect(tester.getCenter(rest).dy, tester.getCenter(skip).dy);
    expect(
      tester.getSize(find.byType(ActionPill).last).width,
      greaterThan(170),
    );
  });

  testWidgets('words too long for one line go under each other, uncut', (
    tester,
  ) async {
    const long = 'Пропустить упражнен';
    await _pump(tester, 'Отдых 2:30', long);
    expect(_isCut(tester, long), isFalse);
    expect(_isCut(tester, 'Отдых 2:30'), isFalse);
    expect(
      tester.getCenter(find.text(long)).dy,
      greaterThan(tester.getCenter(find.text('Отдых 2:30')).dy),
    );
  });
}
