import '../builtin/built_in_program.dart';
import '../builtin/program_categories.dart';
import '../plan/day_range.dart';
import '../profile/training_profile.dart';
import '../templates/plan_templates.dart';

/// A ready-made plan the lifter can pick: a program, a program for one
/// muscle group, a folder of routines or a single routine, wherever in the
/// app's files it comes from.
sealed class PlanOffer {
  const PlanOffer();

  /// Unique among the offers. A routine added from one says so (see
  /// `Routine.origin`).
  String get id;
  String get name;
  String get summary;
  ProgramType get type;

  /// 0 for a plan without weeks.
  int get weekCount;

  /// How many days a week of the plan takes where it is not seven.
  int? get cycleDays => null;

  /// How many days a week it trains; `null` for a single routine, which
  /// says nothing about the week around it.
  DayRange? get daysPerWeek;

  /// Whom it suits; empty when that is not known.
  List<ExperienceLevel> get levels;
  ProgramAudience get audience;
}

/// A full program or a folder of routines of the catalogue.
final class BuiltInOffer extends PlanOffer {
  const BuiltInOffer(this.entry);

  final BuiltInProgram entry;

  @override
  String get id => entry.id;
  @override
  String get name => entry.name;
  @override
  String get summary => entry.summary ?? '';
  @override
  ProgramType get type => entry.categories.type;
  @override
  int get weekCount => entry.weekCount;
  @override
  int? get cycleDays => entry.cycleDays;
  @override
  DayRange get daysPerWeek => entry.daysPerWeek;
  @override
  List<ExperienceLevel> get levels => entry.categories.levels;
  @override
  ProgramAudience get audience => entry.categories.audience;
}

/// A starter program: a cycle of days, with a few weeks or none.
final class ProgramTemplateOffer extends PlanOffer {
  const ProgramTemplateOffer(this.template, this.languageCode);

  final ProgramTemplate template;
  final String languageCode;

  @override
  String get id => template.id;
  @override
  String get name => template.name.of(languageCode);
  @override
  String get summary => template.summary.of(languageCode);
  @override
  ProgramType get type => ProgramType.program;
  @override
  int get weekCount => template.weekRirs.length;
  @override
  DayRange get daysPerWeek => DayRange(template.days.length);
  @override
  List<ExperienceLevel> get levels => template.levels;
  @override
  ProgramAudience get audience => ProgramAudience.all;
}

/// A single starter routine.
final class RoutineTemplateOffer extends PlanOffer {
  const RoutineTemplateOffer(this.template, this.languageCode);

  final RoutineTemplate template;
  final String languageCode;

  @override
  String get id => template.id;
  @override
  String get name => template.name.of(languageCode);
  @override
  String get summary => template.summary.of(languageCode);
  @override
  ProgramType get type => ProgramType.routines;
  @override
  int get weekCount => 0;
  @override
  DayRange? get daysPerWeek => null;
  @override
  List<ExperienceLevel> get levels => template.levels;
  @override
  ProgramAudience get audience => ProgramAudience.all;
}

/// Everything ready-made as one list: the programs, those for one muscle
/// group, then the routines. Within a type the catalogue comes first, in
/// its own order.
List<PlanOffer> planOffers(
  BuiltInIndex index,
  PlanTemplates templates, {
  required String languageCode,
}) {
  final offers = <PlanOffer>[
    for (final entry in index.entries) BuiltInOffer(entry),
    for (final template in templates.programs)
      ProgramTemplateOffer(template, languageCode),
    for (final template in templates.routines)
      RoutineTemplateOffer(template, languageCode),
  ];
  return [
    for (final type in ProgramType.values)
      ...offers.where((offer) => offer.type == type),
  ];
}
