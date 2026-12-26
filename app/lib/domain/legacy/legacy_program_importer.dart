import 'package:collection/collection.dart';

import '../model/program.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import 'legacy_catalog.dart';
import 'legacy_sets.dart';
import 'tally.dart';

/// A program converted from the SoreToday v2 format, with what the
/// conversion could not carry over one to one.
class LegacyImport {
  const LegacyImport(this.program, this.warnings);

  final Program program;
  final List<String> warnings;
}

/// Converts a SoreToday v2 program (every week written out in full) into a
/// [Program]: one base routine per day plus what changes week by week.
///
/// Resolving any week and day of the result gives back the v2 prescription.
LegacyImport importLegacyProgram(Map<String, Object?> json) =>
    _LegacyImporter(json).run();

const _deepEquality = DeepCollectionEquality();

const _weekdays = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

class _LegacyDay {
  _LegacyDay(this.name, this.entries);

  final String name;
  final List<Map<String, Object?>> entries;
}

class _LegacyWeek {
  _LegacyWeek(this.label, this.note, this.days);

  final String? label;
  final String? note;
  final List<_LegacyDay> days;
}

class _WeekDraft {
  final dayNames = <String, String>{};
  final order = <String, List<String>>{};
  final patches = <String, Map<String, Object?>>{};
}

class _Variant {
  _Variant(this.position, this.fields);

  final int position;
  final Map<String, Object?> fields;
}

class _LegacyImporter {
  _LegacyImporter(this.json) : weeks = _readWeeks(json) {
    catalog = LegacyCatalog([
      for (final week in weeks)
        for (final day in week.days) ...day.entries,
    ]);
    drafts = [for (final _ in weeks) _WeekDraft()];
  }

  final Map<String, Object?> json;
  final List<_LegacyWeek> weeks;
  late final LegacyCatalog catalog;
  late final List<_WeekDraft> drafts;
  final warnings = <String>[];
  final techniqueIds = SlugRegistry();
  final usedTechniques = <String>{};

  LegacyImport run() {
    final dayCount = weeks.map((week) => week.days.length).fold(0, _max);
    final days = [for (var d = 0; d < dayCount; d++) _buildDay(d)];
    final name = json['program_name']! as String;
    for (final exercise in catalog.videoConflicts) {
      warnings.add(
        '"$exercise" has more than one video link; kept the most used',
      );
    }
    final program = Program(
      id: (json['program_id'] as String?) ?? slugify(name),
      name: name,
      version: json['version'] as String?,
      shortDescription: json['short_description'] as String?,
      description: json['program_description'] as String?,
      techniques: _techniques(),
      exercises: catalog.exercises,
      days: days,
      weeks: [
        for (final (index, week) in weeks.indexed)
          ProgramWeek(
            label: week.label,
            // The old app had only the subtitle: `Intro Week`, `Block 2 -
            // Deload Week`. The kind is written out, so it stays when the
            // lifter renames the block.
            kind: weekKindOfLabel(week.label),
            note: week.note,
            dayNames: drafts[index].dayNames,
            order: drafts[index].order,
            patches: drafts[index].patches,
          ),
      ],
      schedule: _schedule(),
    );
    return LegacyImport(program, warnings);
  }

  Routine _buildDay(int dayIndex) {
    final dayId = 'd${dayIndex + 1}';
    final names = Tally<String>();
    final variants = <String, Map<int, _Variant>>{};
    for (final (weekIndex, week) in weeks.indexed) {
      if (dayIndex >= week.days.length) {
        warnings.add('Week ${weekIndex + 1} has no day ${dayIndex + 1}');
        continue;
      }
      final day = week.days[dayIndex];
      names.add(day.name);
      for (final (position, entry) in day.entries.indexed) {
        final byWeek = variants.putIfAbsent(_nameOf(entry), () => {});
        if (byWeek.containsKey(weekIndex)) {
          warnings.add('"${_nameOf(entry)}" is listed twice in ${day.name}');
        }
        byWeek[weekIndex] = _Variant(position, _slotFields(entry));
      }
    }
    final slots = _buildSlots(dayId, variants);
    _recordOrder(dayId, dayIndex, slots);
    final baseName = names.top ?? 'Day ${dayIndex + 1}';
    for (final (weekIndex, week) in weeks.indexed) {
      if (dayIndex >= week.days.length) continue;
      final name = week.days[dayIndex].name;
      if (name != baseName) drafts[weekIndex].dayNames[dayId] = name;
    }
    return Routine(id: dayId, name: baseName, slots: slots);
  }

  /// One slot per exercise of the day: its most frequent prescription as
  /// the base, every other week as a patch. Ordered by average position.
  List<Slot> _buildSlots(
    String dayId,
    Map<String, Map<int, _Variant>> variants,
  ) {
    final ranked = <(double, Slot)>[];
    for (final MapEntry(key: name, value: byWeek) in variants.entries) {
      final tally = Tally<Map<String, Object?>>();
      for (final variant in byWeek.values) {
        tally.add(variant.fields);
      }
      final base = tally.top!;
      final slotId = '$dayId.${catalog.idOf(name)}';
      final slot = Slot.fromJson({
        'id': slotId,
        ...base,
        if (byWeek.length != weeks.length)
          'weeks': [for (final weekIndex in byWeek.keys) weekIndex + 1],
      });
      for (final MapEntry(key: weekIndex, value: variant) in byWeek.entries) {
        final patch = _diff(base, variant.fields);
        if (patch.isNotEmpty) drafts[weekIndex].patches[slotId] = patch;
      }
      ranked.add((byWeek.values.map((v) => v.position).average, slot));
    }
    return [
      for (final (_, slot) in ranked.sortedByCompare((r) => r.$1, _compare))
        slot,
    ];
  }

  /// Notes the week's slot order where it differs from the base order.
  void _recordOrder(String dayId, int dayIndex, List<Slot> slots) {
    for (final (weekIndex, week) in weeks.indexed) {
      if (dayIndex >= week.days.length) continue;
      final legacyOrder = [
        for (final entry in week.days[dayIndex].entries)
          '$dayId.${catalog.idOf(_nameOf(entry))}',
      ];
      final baseOrder = [
        for (final slot in slots)
          if (slot.isInWeek(weekIndex + 1)) slot.id,
      ];
      if (!_deepEquality.equals(legacyOrder, baseOrder)) {
        drafts[weekIndex].order[dayId] = legacyOrder;
      }
    }
  }

  /// The slot's fields without its id, as written to the program file.
  Map<String, Object?> _slotFields(Map<String, Object?> entry) {
    final name = _nameOf(entry);
    final note = (entry['notes'] as String?) ?? '';
    final substitutes = [
      for (final alternative in legacyAlternatives(entry))
        legacyAlternativeName(alternative),
    ];
    final technique = entry['last-intensity-technique'] as String?;
    if (technique != null) usedTechniques.add(technique);
    final slot = Slot(
      id: '',
      exerciseId: catalog.idOf(name),
      sets: legacyPlannedSets(entry),
      techniqueId: technique == null ? null : techniqueIds.idOf(technique),
      note: note == catalog.noteOf(name) ? null : note,
      restNote: entry['rest'] as String?,
      inputMode: SetInputMode.fromJson(entry['sets_input_mode'] as String?),
      supersetGroup: entry['superset-group'] as String?,
      supersetRestSeconds: (entry['superset-rest-seconds'] as num?)?.toInt(),
      substitutionIds:
          _deepEquality.equals(substitutes, catalog.substitutionsOf(name))
          ? null
          : [for (final substitute in substitutes) catalog.idOf(substitute)],
    );
    return slot.toJson()..remove('id');
  }

  List<Technique> _techniques() {
    final defined =
        ((json['Last-Set Intensity Techniques'] as List<Object?>?) ?? const [])
            .cast<Map<String, Object?>>();
    final definedNames = {for (final t in defined) t['Name']! as String};
    return [
      for (final technique in defined)
        Technique(
          id: techniqueIds.idOf(technique['Name']! as String),
          name: technique['Name']! as String,
          description: technique['Description'] as String?,
        ),
      for (final name in usedTechniques.difference(definedNames))
        Technique(id: techniqueIds.idOf(name), name: name),
    ];
  }

  List<ScheduleEntry> _schedule() {
    final entries = ((json['weekly_schedule'] as List<Object?>?) ?? const [])
        .cast<Map<String, Object?>>();
    final schedule = <ScheduleEntry>[];
    for (final entry in entries) {
      final weekday = _weekdays.indexOf(
        (entry['day']! as String).toLowerCase(),
      );
      if (weekday < 0) {
        warnings.add('Unknown weekday "${entry['day']}" in the schedule');
        continue;
      }
      final dayName = entry['workout_day'] as String?;
      final dayId = dayName == null ? null : _dayIdNamed(dayName);
      if (dayName != null && dayId == null) {
        warnings.add('Schedule points to an unknown day "$dayName"');
      }
      schedule.add(ScheduleEntry(weekday: weekday + 1, dayId: dayId));
    }
    return schedule;
  }

  String? _dayIdNamed(String name) {
    for (final week in weeks) {
      final index = week.days.indexWhere((day) => day.name == name);
      if (index >= 0) return 'd${index + 1}';
    }
    return null;
  }
}

List<_LegacyWeek> _readWeeks(Map<String, Object?> json) {
  final weeks = (json['weeks']! as Map<String, Object?>)
      .cast<String, Map<String, Object?>>();
  return [
    for (final week in _numbered(weeks.entries, _anyNumber))
      _LegacyWeek(
        week.value['subtitle'] as String?,
        week.value['notes'] as String?,
        [
          for (final day in _numbered(
            week.value.entries.where((e) => e.value is List<Object?>),
            _dayNumber,
          ))
            _LegacyDay(
              day.key,
              (day.value! as List<Object?>).cast<Map<String, Object?>>(),
            ),
        ],
      ),
  ];
}

final _anyNumber = RegExp(r'(\d+)');
final _dayNumber = RegExp(r'^\s*Day\s*(\d+)', caseSensitive: false);

/// The entries in the order of the number in their key (`Week 10`,
/// `Day 2: Upper`). Exports that went through the cloud lose the key order
/// of the file, so the order has to come from the names. Entries keep
/// their order when a key has no number or two keys share one.
List<MapEntry<String, T>> _numbered<T>(
  Iterable<MapEntry<String, T>> entries,
  RegExp pattern,
) {
  final list = entries.toList();
  final numbers = [
    for (final entry in list)
      int.tryParse(pattern.firstMatch(entry.key)?.group(1) ?? ''),
  ];
  if (numbers.contains(null) || numbers.toSet().length != numbers.length) {
    return list;
  }
  final order = List.generate(list.length, (i) => i)
    ..sort((a, b) => numbers[a]!.compareTo(numbers[b]!));
  return [for (final i in order) list[i]];
}

String _nameOf(Map<String, Object?> entry) => entry['exercise name']! as String;

Map<String, Object?> _diff(
  Map<String, Object?> base,
  Map<String, Object?> variant,
) => {
  for (final key in {...base.keys, ...variant.keys})
    if (!_deepEquality.equals(base[key], variant[key])) key: variant[key],
};

int _max(int a, int b) => a > b ? a : b;

int _compare(double a, double b) => a.compareTo(b);
