import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/settings/settings_widgets.dart';

void main() {
  // Bug 2026-12-21: VoiceOver read every switch in Settings as "dimmed".
  testWidgets('a switch row is one enabled, toggled node with a tap', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var on = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: SwitchTile(
            icon: Icons.school_outlined,
            title: "I'm a coach",
            value: true,
            onChanged: (value) => on = value,
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.byType(SwitchTile));
    expect(node.label, contains("I'm a coach"));
    final data = node.getSemanticsData();
    expect(data.flagsCollection.isToggled, Tristate.isTrue);
    expect(data.flagsCollection.isEnabled, Tristate.isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    await tester.tap(find.byType(SwitchTile));
    expect(on, isFalse);
    handle.dispose();
  });
}
