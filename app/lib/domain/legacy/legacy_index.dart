import '../model/exercise.dart';
import '../model/program.dart';
import 'tally.dart';

/// Looks up the ids of a converted program by the names the v2 export uses
/// (exercise names, `Week 3`, `Day 2: Upper`), and collects the exercises
/// the export mentions that the program does not have.
class LegacyIndex {
  LegacyIndex(this.program) {
    for (final exercise in program.exercises) {
      _ids.seed(exercise.name, exercise.id);
      _known.add(exercise.name);
    }
    for (final (index, day) in program.days.indexed) {
      _dayIds[day.name] = day.id;
      _dayIndex[day.id] = index;
    }
    for (final week in program.weeks) {
      for (final MapEntry(key: dayId, value: name) in week.dayNames.entries) {
        _dayIds.putIfAbsent(name, () => dayId);
      }
    }
  }

  final Program program;
  final _ids = SlugRegistry();
  final _known = <String>{};
  final _dayIds = <String, String>{};
  final _dayIndex = <String, int>{};

  /// Exercises found in the export but not in the program, by name.
  final extras = <String, Exercise>{};

  String? dayIdOf(Object? dayName) => _dayIds[dayName];

  int dayIndexOf(String dayId) => _dayIndex[dayId] ?? 0;

  /// The number in `Week 3`; `null` when there is none.
  static int? weekNumberOf(Object? week) {
    final match = RegExp(r'\d+').firstMatch('${week ?? ''}');
    return match == null ? null : int.parse(match.group(0)!);
  }

  /// Id of the exercise called [name], adding it to [extras] when the
  /// program does not know it.
  String exerciseIdOf(
    String name, {
    Object? muscleGroup,
    Object? videoUrl,
    Object? note,
    List<String> substitutionIds = const [],
  }) {
    final id = _ids.idOf(name);
    if (_known.add(name)) {
      extras[name] = Exercise(
        id: id,
        name: name,
        primaryMuscles: [
          for (final muscle in '${muscleGroup ?? ''}'.split('/'))
            if (muscle.trim().isNotEmpty) muscle.trim(),
        ],
        videoUrl: _text(videoUrl),
        note: _text(note),
        substitutionIds: substitutionIds,
      );
    }
    return id;
  }
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;
