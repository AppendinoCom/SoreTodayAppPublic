import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/common/formatting.dart';

void main() {
  test('a line that wraps keeps every number by its word', () {
    // `_` stands for the space no line breaks at, `~` for no break after a
    // dash.
    String shown(String line) =>
        unbroken(line).replaceAll('\u00a0', '_').replaceAll('\u2060', '~');
    expect(
      shown('2 warm-ups · 3 × 8-10 · RIR 3 · rest 3 min'),
      '2 warm-ups · 3_×_8-10 · RIR_3 · rest 3_min',
    );
    expect(
      shown('75% of Back Squat · 72.5–75 kg · RPE 8'),
      '75% of Back Squat · 72.5–~75_kg · RPE_8',
    );
    expect(shown('75% 1RM · 30 s hold · 5 km'), '75%_1RM · 30_s hold · 5_km');
    expect(shown('Integrated Partials · Drop set'), endsWith('Drop set'));
  });

  test('a range is never cut after its dash', () {
    List<String> linesOf(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: const TextStyle(fontSize: 10)),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 115);
      final lines = <String>[];
      for (
        var at = 0;
        at < text.length;
        at = painter.getLineBoundary(TextPosition(offset: at)).end
      ) {
        final line = painter.getLineBoundary(TextPosition(offset: at));
        lines.add(line.textInside(text).trim());
      }
      return lines;
    }

    expect(linesOf('4 sets · 1–2'), ['4 sets · 1–', '2']);
    expect(linesOf(unbroken('4 sets · 1–2')), ['4 sets ·', '1–\u20602']);
  });
}
