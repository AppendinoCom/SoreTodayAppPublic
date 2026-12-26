import 'dart:convert';

import 'package:collection/collection.dart';

import '../model/exercise.dart';
import '../model/program.dart';

/// The name of the file with a collection's [FormerExercises].
const formerExercisesFile = 'former_exercises.json';

const _idsKey = 'ids';

/// The key of the [FormerExercises.slots]; no exercise has this id.
const _slotsKey = 'slots';

/// What of an exercise a newer version of a program brings along.
enum ExerciseField {
  name,
  video,
  note,
  subs;

  /// What [exercise] says: a text or `null`, the ids of its substitutions.
  Object? of(Exercise exercise) => switch (this) {
    name => exercise.name,
    video => exercise.videoUrl,
    note => exercise.note,
    subs => exercise.substitutionIds,
  };
}

/// What the programs of the app said about their exercises in earlier
/// versions and no longer do, and where they had them.
///
/// The app stores one exercise per id and not where each of its values
/// came from. A stored value found here is one the app brought and nobody
/// changed; any other is the lifter's, or another program's, and stays.
/// The same goes for the slots of a stored program (see [slotsBefore]).
class FormerExercises {
  const FormerExercises([
    this._byId = const {},
    this.ids = const {},
    this.slots = const {},
  ]);

  factory FormerExercises.decode(String text) {
    final byId = <String, Map<ExerciseField, List<Object?>>>{};
    final ids = <String, String>{};
    final json = jsonDecode(text) as Map<String, Object?>;
    final slots = json.remove(_slotsKey) as Map<String, Object?>? ?? const {};
    for (final MapEntry(key: id, :value) in json.entries) {
      for (final MapEntry(:key, value: values)
          in (value! as Map<String, Object?>).entries) {
        if (key == _idsKey) {
          for (final former in values! as List<Object?>) {
            ids[former! as String] = id;
          }
        } else {
          (byId[id] ??= {})[ExerciseField.values.byName(key)] =
              values! as List<Object?>;
        }
      }
    }
    return FormerExercises(byId, ids, {
      for (final MapEntry(key: programId, :value) in slots.entries)
        programId: {...(value! as List<Object?>).cast<String>()},
    });
  }

  /// Everything [exercises] say.
  factory FormerExercises.of(Iterable<Exercise> exercises) =>
      FormerExercises().merged([
        for (final exercise in exercises)
          FormerExercises({
            exercise.id: {
              for (final field in ExerciseField.values)
                field: [field.of(exercise)],
            },
          }),
      ]);

  /// Everything the exercises of [program] say, and its slots.
  factory FormerExercises.ofProgram(Program program) =>
      FormerExercises.of(program.exercises).merged([
        FormerExercises(const {}, const {}, {
          program.id: {
            for (final day in program.days)
              for (final slot in day.slots) slot.id,
          },
        }),
      ]);

  /// Exercise id to the values it had, each once.
  final Map<String, Map<ExerciseField, List<Object?>>> _byId;

  /// The id an exercise has today by each it had: one that was there twice
  /// under two spellings is one now.
  final Map<String, String> ids;

  /// The slots each program had, by the program's id.
  final Map<String, Set<String>> slots;

  bool get isEmpty => _byId.isEmpty && ids.isEmpty && slots.isEmpty;

  /// The slots the program [programId] had in earlier versions and no
  /// longer does, also under the ids their exercises have today. Any other
  /// slot of a copy it does not have is the lifter's.
  Set<String> slotsBefore(String programId) => {
    for (final slot in slots[programId] ?? const <String>{}) ...{
      slot,
      if (slot.split('.') case [final day, final exercise])
        '$day.${ids[exercise] ?? exercise}',
    },
  };

  /// Whether [value] is what an earlier version said. Substitutions are the
  /// same under former [ids] as under those of today: the app renames the
  /// stored ones.
  bool hasSaid(String exerciseId, ExerciseField field, Object? value) {
    final values = _byId[exerciseId]?[field];
    if (field != ExerciseField.subs || ids.isEmpty) return _has(values, value);
    Object? today(Object? subs) =>
        subs is List ? substitutionsOfToday(subs, ids, of: exerciseId) : subs;
    return _has([...?values?.map(today)], today(value));
  }

  /// The former [ids] of [exercises].
  Map<String, String> idsBefore(Iterable<Exercise> exercises) {
    final today = {for (final exercise in exercises) exercise.id};
    return {
      for (final MapEntry(key: former, value: now) in ids.entries)
        if (today.contains(now)) former: now,
    };
  }

  /// These values and those of [others], each once.
  FormerExercises merged(Iterable<FormerExercises> others) {
    final all = <String, Map<ExerciseField, List<Object?>>>{};
    for (final each in [this, ...others]) {
      each._forEach((id, field, value) {
        final values = (all[id] ??= {})[field] ??= [];
        if (!_has(values, value)) values.add(value);
      });
    }
    final allSlots = <String, Set<String>>{};
    for (final each in [this, ...others]) {
      for (final MapEntry(key: programId, value: slots) in each.slots.entries) {
        (allSlots[programId] ??= {}).addAll(slots);
      }
    }
    return FormerExercises(all, {
      ...ids,
      for (final other in others) ...other.ids,
    }, allSlots);
  }

  /// The values of the exercises of [today] that none of them says any
  /// more, and all there are under their former ids. Of [programs], each
  /// with the ids it had before, the slots they no longer have.
  FormerExercises before(
    Iterable<Exercise> today, {
    Map<Program, List<String>> programs = const {},
  }) {
    final now = FormerExercises.of(today);
    final former = {
      for (final MapEntry(:key, value: id) in ids.entries)
        if (now._byId.containsKey(id) && !now._byId.containsKey(key)) key: id,
    };
    final left = <String, Map<ExerciseField, List<Object?>>>{};
    _forEach((id, field, value) {
      final isToday = now._byId.containsKey(id);
      if (!isToday && !former.containsKey(id)) return;
      if (now.hasSaid(id, field, value)) return;
      ((left[id] ??= {})[field] ??= []).add(value);
    });
    return FormerExercises(left, former, {
      for (final MapEntry(key: program, value: formerIds) in programs.entries)
        if (_slotsGoneFrom(program, formerIds) case final gone
            when gone.isNotEmpty)
          program.id: gone,
    });
  }

  Set<String> _slotsGoneFrom(Program program, List<String> formerIds) =>
      {
        for (final id in [program.id, ...formerIds]) ...?slots[id],
      }.difference({
        for (final day in program.days)
          for (final slot in day.slots) slot.id,
      });

  /// These values but those [other] has.
  FormerExercises without(FormerExercises other) {
    final left = <String, Map<ExerciseField, List<Object?>>>{};
    _forEach((id, field, value) {
      if (other.hasSaid(id, field, value)) return;
      ((left[id] ??= {})[field] ??= []).add(value);
    });
    return FormerExercises(
      left,
      {
        for (final MapEntry(key: former, value: id) in ids.entries)
          if (other.ids[former] != id) former: id,
      },
      {
        for (final MapEntry(key: programId, value: ids) in slots.entries)
          if (ids.difference(other.slots[programId] ?? const {}) case final own
              when own.isNotEmpty)
            programId: own,
      },
    );
  }

  /// The file, always the same for the same values.
  String encode() {
    final json = {
      if (slots.isNotEmpty)
        _slotsKey: {
          for (final programId in slots.keys.sorted())
            programId: slots[programId]!.sorted(),
        },
      for (final id in {..._byId.keys, ...ids.values}.sorted())
        id: {
          if (ids.values.contains(id))
            _idsKey: [
              for (final former in ids.keys.sorted())
                if (ids[former] == id) former,
            ],
          for (final field in ExerciseField.values)
            if (_byId[id]?[field] case final values?)
              field.name: values.sortedBy(jsonEncode),
        },
    };
    return '${const JsonEncoder.withIndent('  ').convert(json)}\n';
  }

  void _forEach(void Function(String, ExerciseField, Object?) visit) {
    for (final MapEntry(key: id, value: fields) in _byId.entries) {
      for (final MapEntry(key: field, value: values) in fields.entries) {
        for (final value in values) {
          visit(id, field, value);
        }
      }
    }
  }
}

/// The substitutions [subs] of the exercise [of] with the ids of today by
/// their former ones [ids], each once and never the exercise itself.
List<String> substitutionsOfToday(
  Iterable<Object?> subs,
  Map<String, String> ids, {
  required String? of,
}) => {
  for (final id in subs.cast<String>())
    if ((ids[id] ?? id) != (ids[of] ?? of)) ids[id] ?? id,
}.toList();

bool _has(List<Object?>? values, Object? value) =>
    values != null &&
    values.any((each) => const DeepCollectionEquality().equals(each, value));
