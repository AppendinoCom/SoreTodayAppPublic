import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/built_in_program.dart';
import 'package:soretoday/domain/builtin/program_categories.dart';
import 'package:soretoday/domain/catalogue/name_match.dart';
import 'package:soretoday/domain/catalogue/plan_filter.dart';
import 'package:soretoday/domain/catalogue/plan_offer.dart';
import 'package:soretoday/domain/plan/day_range.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/templates/plan_templates.dart';

const _beginner = ExperienceLevel.beginner;
const _intermediate = ExperienceLevel.intermediate;
const _advanced = ExperienceLevel.advanced;

BuiltInOffer _offer(
  String name, {
  DayRange days = const DayRange(4),
  ProgramType type = ProgramType.program,
  List<ExperienceLevel> levels = const [_intermediate],
  ProgramAudience audience = ProgramAudience.all,
}) => BuiltInOffer(
  BuiltInProgram(
    id: name,
    name: name,
    file: '$name.json',
    daysPerWeek: days,
    weekCount: type == ProgramType.routines ? 0 : 8,
    categories: ProgramCategories(
      type: type,
      levels: levels,
      audience: audience,
    ),
  ),
);

const _single = RoutineTemplateOffer(
  RoutineTemplate(
    id: 'push',
    name: LocalText({'en': 'Push'}),
    summary: LocalText({'en': ''}),
    slots: [],
  ),
  'en',
);

List<String> _names(PlanFilter filter, List<PlanOffer> offers) => [
  for (final offer in filter.of(offers)) offer.name,
];

void main() {
  test('nothing set shows everything', () {
    final offers = [_offer('A', audience: ProgramAudience.women), _single];
    expect(const PlanFilter().of(offers), offers);
    expect(const PlanFilter(query: '  ').of(offers), offers);
    expect(const PlanFilter(query: '  ').active, isEmpty);
  });

  test('a range of days fits every count in it and no other', () {
    final offers = [
      _offer('3 to 6', days: const DayRange(3, 6)),
      _offer('4'),
      _single,
    ];
    for (final (day, names) in [
      (2, <String>[]),
      (3, ['3 to 6']),
      (4, ['3 to 6', '4']),
      (5, ['3 to 6']),
      (6, ['3 to 6']),
      (7, <String>[]),
    ]) {
      expect(_names(PlanFilter(days: {day}), offers), names, reason: '$day');
    }
    expect(_names(const PlanFilter(days: {2, 4}), offers), ['3 to 6', '4']);
  });

  test('any of the levels will do; an unknown one is not held against', () {
    final offers = [
      _offer('new', levels: const [_beginner]),
      _offer('both', levels: const [_intermediate, _advanced]),
      _offer('unknown', levels: const []),
    ];
    expect(_names(const PlanFilter(levels: {_beginner}), offers), [
      'new',
      'unknown',
    ]);
    expect(_names(const PlanFilter(levels: {_beginner, _advanced}), offers), [
      'new',
      'both',
      'unknown',
    ]);
  });

  test('a plan for everyone fits whomever it is asked for', () {
    final offers = [
      _offer('all'),
      _offer('women', audience: ProgramAudience.women),
      _offer('men', audience: ProgramAudience.men),
    ];
    List<String> names(ProgramAudience? audience) =>
        _names(PlanFilter(audience: audience), offers);
    expect(names(ProgramAudience.women), ['women', 'all']);
    expect(names(ProgramAudience.men), ['men', 'all']);
    // Nobody's plan is hidden until it is asked for.
    expect(names(null), ['all', 'women', 'men']);
    expect(names(ProgramAudience.all), ['all', 'women', 'men']);
    expect(const PlanFilter(audience: ProgramAudience.all).active, isEmpty);
  });

  test('what is made for them comes first of its type', () {
    const women = ProgramAudience.women;
    const folder = ProgramType.routines;
    final offers = [
      _offer('program'),
      _offer('for women', audience: women),
      _offer('folder', type: folder),
      _offer('folder for women', type: folder, audience: women),
    ];
    // The list has a heading for each type, so the types stay together.
    expect(_names(const PlanFilter(audience: women), offers), [
      'for women',
      'program',
      'folder for women',
      'folder',
    ]);
  });

  test('every part that is set has to fit', () {
    final offers = [
      _offer('Upper 4', levels: const [_beginner]),
      _offer('Upper 5', days: const DayRange(5), levels: const [_beginner]),
      _offer('Lower 4', levels: const [_beginner]),
      _offer(
        'Upper routines',
        type: ProgramType.routines,
        levels: const [_beginner],
      ),
      _offer('Upper hard', levels: const [_advanced]),
    ];
    const filter = PlanFilter(
      query: 'upper',
      types: {ProgramType.program},
      days: {4},
      levels: {_beginner},
    );
    expect(_names(filter, offers), ['Upper 4']);
    expect(filter.active, [
      PlanCriterion.query,
      PlanCriterion.type,
      PlanCriterion.days,
      PlanCriterion.level,
    ]);
    for (final criterion in filter.active) {
      final looser = filter.without(criterion);
      expect(looser.active, isNot(contains(criterion)));
      expect(looser.of(offers), hasLength(2), reason: '$criterion');
    }
  });

  group('when nothing fits', () {
    final offers = [
      _offer('Upper', levels: const [_beginner]),
      _offer('Lower', levels: const [_beginner]),
      _offer('Full', days: const DayRange(6), levels: const [_advanced]),
    ];

    test('each part whose loss alone helps is offered, the best first', () {
      const filter = PlanFilter(days: {6}, levels: {_beginner});
      expect(filter.of(offers), isEmpty);
      expect(looseningsOf(filter, offers), [
        (criterion: PlanCriterion.days, count: 2),
        (criterion: PlanCriterion.level, count: 1),
      ]);
    });

    test('a part that is not to blame is not', () {
      const filter = PlanFilter(
        types: {ProgramType.program},
        days: {2},
        levels: {_beginner},
      );
      expect(looseningsOf(filter, offers), [
        (criterion: PlanCriterion.days, count: 2),
      ]);
    });

    test('none is when it takes more than one', () {
      const filter = PlanFilter(query: 'zzz', days: {2});
      expect(looseningsOf(filter, offers), isEmpty);
    });
  });

  test('a name matches word by word, whatever the case and apostrophe', () {
    expect(nameMatches('Push A', 'push'), isTrue);
    expect(nameMatches('Push A', ' a '), isTrue);
    expect(nameMatches('Push A', 'pull'), isFalse);
    expect(nameMatches('Push A', '  '), isFalse);
    expect(nameMatches('Upper/Lower 4x: Beginner', 'beginner  upper'), isTrue);
    expect(nameMatches('Upper/Lower 4x: Beginner', 'upper 5x'), isFalse);
    expect(nameMatches('Shoulders: Women’s Edition', "women's"), isTrue);
    expect(nameMatches("Women's Program", 'women’s'), isTrue);
  });
}
