import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/shell/scroll_to_top.dart';

/// Switching tabs puts every page back at its top.
void main() {
  testWidgets('vertical lists go to the top, sideways ones stay', (
    tester,
  ) async {
    final down = ScrollController();
    final offstage = ScrollController();
    final sideways = ScrollController();
    addTearDown(down.dispose);
    addTearDown(offstage.dispose);
    addTearDown(sideways.dispose);
    final key = GlobalKey();

    Widget list(ScrollController controller, Axis axis) => SizedBox(
      height: 200,
      width: 200,
      child: ListView.builder(
        controller: controller,
        scrollDirection: axis,
        itemCount: 50,
        itemExtent: 50,
        itemBuilder: (_, i) => Text('$i'),
      ),
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          key: key,
          children: [
            list(down, Axis.vertical),
            Offstage(child: list(offstage, Axis.vertical)),
            list(sideways, Axis.horizontal),
          ],
        ),
      ),
    );
    down.jumpTo(400);
    offstage.jumpTo(300);
    sideways.jumpTo(250);

    scrollToTop(key.currentContext!);

    expect(down.offset, 0);
    expect(offstage.offset, 0);
    expect(sideways.offset, 250);
  });
}
