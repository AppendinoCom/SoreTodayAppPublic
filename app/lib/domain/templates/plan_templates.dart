import '../model/planned_set.dart';
import '../model/program.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import '../profile/training_profile.dart';

/// A text of a template in the languages it was written in.
class LocalText {
  const LocalText(this.byLanguage);

  factory LocalText.fromJson(Object? json) => LocalText(
    (json as Map<String, Object?>? ?? const {}).cast<String, String>(),
  );

  final Map<String, String> byLanguage;

  /// The text in [languageCode], in English when it has none in it.
  String of(String languageCode) =>
      byLanguage[languageCode] ?? byLanguage['en'] ?? '';
}

/// A starter routine that comes with the app, to be added as the lifter's
/// own. Its slots carry no ids worth keeping; a copy gets new ones.
class RoutineTemplate {
  const RoutineTemplate({
    required this.id,
    required this.name,
    required this.summary,
    required this.slots,
    this.levels = const [],
  });

  factory RoutineTemplate.fromJson(Map<String, Object?> json) =>
      RoutineTemplate(
        id: json['id']! as String,
        name: LocalText.fromJson(json['name']),
        summary: LocalText.fromJson(json['summary']),
        slots: _slots(json['slots']),
        levels: _levels(json['levels']),
      );

  final String id;
  final LocalText name;
  final LocalText summary;
  final List<Slot> slots;

  /// Whom it suits, by experience.
  final List<ExperienceLevel> levels;

  /// The routine as it reads before it is anybody's: for a preview.
  Routine preview(String languageCode) =>
      Routine(id: id, name: name.of(languageCode), slots: slots);

  /// A routine of the lifter's own made from the template.
  Routine build({
    required String id,
    required String languageCode,
    required String Function() newSlotId,
  }) => Routine(
    id: id,
    name: name.of(languageCode),
    slots: [for (final slot in slots) _withId(slot, newSlotId())],
    origin: this.id,
  );
}

/// One day of a [ProgramTemplate]: a routine template by reference or its
/// own slots, and the name the day carries in the program.
class TemplateDay {
  const TemplateDay({this.routineId, this.name, this.slots = const []});

  factory TemplateDay.fromJson(Map<String, Object?> json) => TemplateDay(
    routineId: json['routine'] as String?,
    name: json['name'] == null ? null : LocalText.fromJson(json['name']),
    slots: _slots(json['slots']),
  );

  final String? routineId;
  final LocalText? name;
  final List<Slot> slots;
}

/// A starter program that comes with the app. Without [weekRirs] it is a
/// plain cycle of days; with them it has as many weeks, each with its
/// effort target on every working set.
class ProgramTemplate {
  const ProgramTemplate({
    required this.id,
    required this.name,
    required this.summary,
    required this.days,
    this.weekRirs = const [],
    this.levels = const [],
  });

  factory ProgramTemplate.fromJson(Map<String, Object?> json) =>
      ProgramTemplate(
        id: json['id']! as String,
        name: LocalText.fromJson(json['name']),
        summary: LocalText.fromJson(json['summary']),
        days: [
          for (final day in (json['days'] as List<Object?>? ?? const []))
            TemplateDay.fromJson(day! as Map<String, Object?>),
        ],
        weekRirs: [
          for (final week in (json['weeks'] as List<Object?>? ?? const []))
            (week! as Map<String, Object?>)['rir']! as num,
        ],
        levels: _levels(json['levels']),
      );

  final String id;
  final LocalText name;
  final LocalText summary;
  final List<TemplateDay> days;

  /// The target reps in reserve of each week, first week first.
  final List<num> weekRirs;

  /// Whom it suits, by experience.
  final List<ExperienceLevel> levels;
}

/// The starter routines and programs that come with the app.
class PlanTemplates {
  const PlanTemplates({this.routines = const [], this.programs = const []});

  factory PlanTemplates.fromJson(Map<String, Object?> json) => PlanTemplates(
    routines: [
      for (final routine in (json['routines'] as List<Object?>? ?? const []))
        RoutineTemplate.fromJson(routine! as Map<String, Object?>),
    ],
    programs: [
      for (final program in (json['programs'] as List<Object?>? ?? const []))
        ProgramTemplate.fromJson(program! as Map<String, Object?>),
    ],
  );

  final List<RoutineTemplate> routines;
  final List<ProgramTemplate> programs;

  /// The days of a program template as routines, named and with the slots
  /// of the routine template a day refers to. Slot ids are unique in the
  /// program: `d2.s3`.
  List<Routine> daysOf(ProgramTemplate program, String languageCode) => [
    for (final (index, day) in program.days.indexed)
      _dayOf(day, 'd${index + 1}', languageCode),
  ];

  Routine _dayOf(TemplateDay day, String dayId, String languageCode) {
    final routine = routines
        .where((routine) => routine.id == day.routineId)
        .firstOrNull;
    final slots = routine?.slots ?? day.slots;
    return Routine(
      id: dayId,
      name: (day.name ?? routine?.name)?.of(languageCode) ?? dayId,
      slots: [
        for (final (index, slot) in slots.indexed)
          _withId(slot, '$dayId.s${index + 1}'),
      ],
    );
  }

  /// A program of the lifter's own made from the template.
  Program buildProgram(
    ProgramTemplate template, {
    required String id,
    required String languageCode,
  }) {
    final days = [
      for (final day in daysOf(template, languageCode))
        day.copyWith(origin: template.id),
    ];
    return Program(
      id: id,
      name: template.name.of(languageCode),
      shortDescription: template.summary.of(languageCode),
      days: days,
      weeks: [
        for (final rir in template.weekRirs)
          ProgramWeek(
            patches: {
              for (final day in days)
                for (final slot in day.slots)
                  slot.id: {'sets': _withRir(slot, rir).toJson()['sets']},
            },
          ),
      ],
    );
  }
}

List<Slot> _slots(Object? json) => [
  for (final (index, slot) in (json as List<Object?>? ?? const []).indexed)
    Slot.fromJson({...slot! as Map<String, Object?>, 'id': 's${index + 1}'}),
];

List<ExperienceLevel> _levels(Object? json) => [
  for (final level in (json as List<Object?>? ?? const []))
    ExperienceLevel.values.byName(level! as String),
];

Slot _withId(Slot slot, String id) =>
    Slot.fromJson({...slot.toJson(), 'id': id});

/// The slot's working sets with the effort target [rir]; a slot of working
/// sets only, as the templates have them.
Slot _withRir(Slot slot, num rir) => Slot(
  id: slot.id,
  exerciseId: slot.exerciseId,
  sets: [
    for (final set in slot.sets)
      set.type == SetType.working
          ? PlannedSet.fromJson({...set.toJson(), 'rir': rir})
          : set,
  ],
);
