import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/plan/emphasis.dart';

void main() {
  List<String> split(String text) => [
    for (final piece in splitEmphasis(text))
      piece.isStrong ? '<${piece.text}>' : piece.text,
  ];

  test('a text without marks is one piece', () {
    expect(split('Lean back by ~15°.'), ['Lean back by ~15°.']);
    expect(split(''), isEmpty);
  });

  test('marked parts come out strong, without their marks', () {
    expect(split('**RIR System:**\nI use **RIR** here.'), [
      '<RIR System:>',
      '\nI use ',
      '<RIR>',
      ' here.',
    ]);
  });

  test('a mark without its pair stays as written', () {
    expect(split('2 ** 3'), ['2 ** 3']);
    expect(split('**a** and ** b'), ['<a>', ' and ** b']);
    expect(split('****'), isEmpty);
  });
}
