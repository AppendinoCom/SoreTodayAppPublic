import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';

/// material_ui 1.12 made dialogs and sheets dim the page less than the
/// app always has; the theme keeps the old barrier.
void main() {
  for (final brightness in Brightness.values) {
    test('dialogs and sheets keep the black54 barrier ($brightness)', () {
      final theme = appTheme(brightness);
      expect(theme.dialogTheme.barrierColor, Colors.black54);
      expect(theme.bottomSheetTheme.modalBarrierColor, Colors.black54);
    });
  }
}
