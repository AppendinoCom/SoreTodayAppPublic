import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/built_in_program.dart';
import 'package:soretoday/domain/builtin/program_categories.dart';
import 'package:soretoday/domain/catalogue/owned_offers.dart';
import 'package:soretoday/domain/catalogue/plan_filter.dart';
import 'package:soretoday/domain/catalogue/plan_offer.dart';
import 'package:soretoday/domain/catalogue/shown_offers.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/templates/plan_templates.dart';

import '../../support/shared_sheets.dart';

/// The cases the API reads too (`fixtures/plan-catalog.json`).
void main() {
  final shared = sharedFixture('plan-catalog');
  final offers = planOffers(
    BuiltInIndex.fromJson(
      shared['index']! as Map<String, Object?>,
      collection: 'c',
    ),
    PlanTemplates.fromJson(shared['templates']! as Map<String, Object?>),
    languageCode: 'en',
  );

  Set<T> valuesOf<T>(Object? json, T Function(Object value) read) => {
    for (final value in json as List<Object?>? ?? const <Object?>[])
      read(value!),
  };

  PlanFilter filterOf(Map<String, Object?> json) => PlanFilter(
    query: json['query'] as String? ?? '',
    types: valuesOf(
      json['types'],
      (name) => ProgramType.values.byName(name as String),
    ),
    days: valuesOf(json['days'], (count) => count as int),
    levels: valuesOf(
      json['levels'],
      (name) => ExperienceLevel.values.byName(name as String),
    ),
    audience: json['audience'] == null
        ? null
        : ProgramAudience.values.byName(json['audience']! as String),
  );

  group('a filter', () {
    for (final c in casesOf(shared, 'filters')) {
      test(c['name']! as String, () {
        final filter = filterOf(c['filter']! as Map<String, Object?>);
        expect([for (final offer in filter.of(offers)) offer.id], c['ids']);
      });
    }
  });

  group('what the lifter has', () {
    for (final c in casesOf(shared, 'owned')) {
      test(c['name']! as String, () {
        final owned = ownedOffers(
          offers,
          programs: [
            for (final json in casesOf(c, 'programs')) Program.fromJson(json),
          ],
          routines: [
            for (final json in casesOf(c, 'routines')) Routine.fromJson(json),
          ],
        );
        expect(owned, (c['owned']! as Map<String, Object?>).keys.toSet());
      });
    }
  });

  group('a plan and its public copy', () {
    final shown = shared['shown']! as Map<String, Object?>;
    final offers = <PlanOffer>[
      for (final plan in casesOf(shown, 'plans'))
        BuiltInOffer(
          BuiltInProgram.fromJson({
            'name': 'Plan',
            'file': 'plan.json',
            'daysPerWeek': 3,
            'weeks': 8,
            ...plan,
          }, collection: 'c'),
        ),
    ];
    for (final c in casesOf(shown, 'cases')) {
      test(c['name']! as String, () {
        final owned = {...(c['owned']! as List<Object?>).cast<String>()};
        final ids = [for (final o in offersToShow(offers, owned: owned)) o.id];
        expect(ids, c['ids']);
      });
    }
  });
}
