import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/plan_texts.dart';

void main() {
  final texts = PlanTexts.decode(
    '{"Deload Week":"Ľahší týždeň","Brace first.":"Najprv spevni trup.",'
    '"Push":"Tlaky","Upper 1":"Vrch 1","Full Body · 3 days":"Celé telo"}',
  );

  test('a text of ours is shown in the language, another as written', () {
    expect(texts.of('Deload Week'), 'Ľahší týždeň');
    expect(texts.of('My week'), 'My week');
    expect(PlanTexts.none.of('Deload Week'), 'Deload Week');
  });

  test('a paragraph the lifter added stays beside ours', () {
    expect(
      texts.of('My own note.\n\nBrace first.'),
      'My own note.\n\nNajprv spevni trup.',
    );
  });

  test('a routine keeps the everyday name its lifter may have given it', () {
    expect(texts.of('Push'), 'Tlaky');
    expect(texts.ofRoutine('Push'), 'Push');
    expect(texts.ofRoutine('Upper 1'), 'Upper 1');
    expect(texts.ofRoutine('Full Body · 3 days'), 'Celé telo');
  });
}
