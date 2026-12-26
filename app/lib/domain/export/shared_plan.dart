import 'dart:convert';

import 'plan_file.dart';

/// One day of a shared plan as the app shows it before taking it in: a
/// program's day or a routine, with its exercises by name.
class SharedPlanDay {
  const SharedPlanDay({required this.name, required this.exercises});

  final String name;
  final List<String> exercises;
}

/// A plan behind a public link (`GET /v1/public/shares/<slug>`): what the
/// page shows and the plan file to take in.
class SharedPlan {
  const SharedPlan({
    required this.name,
    required this.plan,
    required this.days,
    required this.weeks,
    this.author,
  });

  /// Reads the server's answer; throws a [PlanFormatException] when the
  /// plan inside is not one this app can take in.
  factory SharedPlan.fromJson(Map<String, Object?> json) {
    final plan = decodePlanFile(jsonEncode(json['plan']));
    final names = <String, String>{
      for (final MapEntry(:key, :value)
          in (json['exercises'] as Map? ?? const {}).entries)
        if (value case {'name': final String name}) key as String: name,
    };
    final summary = json['summary'] as Map? ?? const {};
    return SharedPlan(
      name: json['name'] as String? ?? plan.name ?? '',
      author: json['author_name'] as String?,
      plan: plan,
      days: _days(plan, names),
      weeks: summary['weeks'] as int? ?? 0,
    );
  }

  final String name;
  final String? author;
  final PlanFile plan;
  final List<SharedPlanDay> days;
  final int weeks;

  bool get isProgram => plan.kind == PlanKind.program;
}

List<SharedPlanDay> _days(PlanFile plan, Map<String, String> names) {
  final own = {for (final exercise in plan.exercises) exercise.id: exercise};
  String nameOf(String id) => names[id] ?? own[id]?.name ?? id;
  final routines = plan.programs.isNotEmpty
      ? plan.programs.first.program.days
      : [for (final entry in plan.routines) entry.routine];
  return [
    for (final routine in routines)
      SharedPlanDay(
        name: routine.name,
        exercises: [for (final slot in routine.slots) nameOf(slot.exerciseId)],
      ),
  ];
}
