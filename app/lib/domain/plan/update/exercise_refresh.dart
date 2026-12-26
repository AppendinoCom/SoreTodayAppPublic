import 'package:collection/collection.dart';

import '../../builtin/former_exercises.dart';
import '../../model/exercise.dart';
import '../../model/program.dart';
import '../../model/slot_change.dart';
import '../../program_resolver.dart';
import '../edit/program_parts.dart';
import 'former_ids.dart';

const _equality = DeepCollectionEquality();

/// An exercise the app has, as it is and as a newer program has it.
class ExerciseRefresh {
  const ExerciseRefresh({required this.from, required this.to});

  final Exercise from;
  final Exercise to;

  /// Another name; `EZ Bar Curl` and `EZ-Bar Curl` are one.
  bool get isRenamed => _isOtherName(from.name, to.name);

  bool get hasNewVideo => from.videoUrl != to.videoUrl;
}

/// What an exercise is called, and what it is called after an update.
typedef ExerciseRename = ({String from, String to});

/// A program the lifter has besides the one that is updated.
typedef OtherProgram = ({Program program, List<SlotChange> swaps});

/// What a newer version of a program changes about the exercises the app
/// already has ([known]).
///
/// Of what [latest] says about one, only that takes the place of a stored
/// value which an earlier version brought ([former]) and nobody changed
/// since: a video the lifter set stays, and so do their own exercises. A
/// note and the substitutions also stay where one of [others] reads them:
/// it would say something else from now on, though it was not updated.
///
/// What an exercise needs is taken over where the app does not know it.
List<ExerciseRefresh> refreshedExercises(
  Program latest, {
  required Map<String, Exercise> known,
  required FormerExercises former,
  Iterable<OtherProgram> others = const [],
}) {
  final read = _readByOthers(others);
  return [
    for (final fresh in latest.exercises)
      if (known[fresh.id] case final stored?
          when stored.source == ExerciseSource.program)
        if (_changedFields(stored, fresh, former, read) case final fields
            when fields.isNotEmpty || _lacksEquipment(stored, fresh))
          ExerciseRefresh(from: stored, to: _refreshed(stored, fresh, fields)),
  ];
}

/// The videos the lifter set on an exercise under a former id ([ids]), by
/// its id of today in [latest]; `null` where they took it away. One they
/// chose under today's id, too, stays.
Map<String, String?> videosSetBefore(
  FormerIds ids, {
  required Iterable<Exercise> latest,
  required Map<String, Exercise> known,
  required FormerExercises former,
}) {
  final fresh = {for (final each in latest) each.id: each.videoUrl};
  bool isChosen(String id) {
    final stored = known[id];
    return stored != null &&
        stored.videoUrl != fresh[ids[id] ?? id] &&
        !former.hasSaid(id, ExerciseField.video, stored.videoUrl);
  }

  return {
    for (final MapEntry(key: before, value: now) in ids.entries)
      if (isChosen(before) && !isChosen(now)) now: known[before]!.videoUrl,
  };
}

/// The exercises of [stored] that go by another name after an update: those
/// that get one ([refreshes]), and those under a former id ([ids]), which
/// become the exercise of today. [known] are the exercises before the
/// update, [knownAfter] those after it.
List<ExerciseRename> exerciseRenames(
  Program stored,
  FormerIds ids, {
  required Iterable<ExerciseRefresh> refreshes,
  required Map<String, Exercise> known,
  required Map<String, Exercise> knownAfter,
}) {
  final planned = {
    for (final day in stored.days)
      for (final state in dayStates(stored, day.id).values)
        for (final slot in state.slots.values) slot['exercise'],
  };
  return {
    for (final each in refreshes)
      if (each.isRenamed)
        (from: each.from.name.trim(), to: each.to.name.trim()),
    for (final MapEntry(key: before, value: now) in ids.entries)
      if (planned.contains(before))
        if ((known[before]?.name, knownAfter[now]?.name)
            case (final from?, final to?) when _isOtherName(from, to))
          (from: from.trim(), to: to.trim()),
  }.toList();
}

Set<ExerciseField> _changedFields(
  Exercise stored,
  Exercise fresh,
  FormerExercises former,
  Map<ExerciseField, Set<String>> read,
) => {
  for (final field in ExerciseField.values)
    if (former.hasSaid(stored.id, field, field.of(stored)) &&
        !_equality.equals(field.of(stored), field.of(fresh)) &&
        !(read[field]?.contains(stored.id) ?? false))
      field,
};

bool _lacksEquipment(Exercise stored, Exercise fresh) =>
    stored.equipment.isEmpty && fresh.equipment.isNotEmpty;

Exercise _refreshed(
  Exercise stored,
  Exercise fresh,
  Set<ExerciseField> fields,
) => stored.copyWith(
  name: fields.contains(ExerciseField.name) ? fresh.name : null,
  videoUrl: fields.contains(ExerciseField.video) ? () => fresh.videoUrl : null,
  note: fields.contains(ExerciseField.note) ? () => fresh.note : null,
  substitutionIds: fields.contains(ExerciseField.subs)
      ? fresh.substitutionIds
      : null,
  equipment: _lacksEquipment(stored, fresh) ? fresh.equipment : null,
);

/// The exercises whose own note or substitutions a slot of [programs]
/// shows, having none itself.
Map<ExerciseField, Set<String>> _readByOthers(Iterable<OtherProgram> programs) {
  final notes = <String>{}, subs = <String>{};
  for (final (:program, :swaps) in programs) {
    for (final day in program.days) {
      for (var week = 1; week <= weekCountOf(program); week++) {
        for (final slot in resolveProgramDay(program, week, day.id).slots) {
          if (slot.note == null) notes.add(slot.exerciseId);
          if (slot.substitutionIds == null) subs.add(slot.exerciseId);
        }
      }
    }
    for (final swap in swaps) {
      final id = swap.patch?['exercise'] as String?;
      if (id == null) continue;
      if (swap.patch!['note'] == null) notes.add(id);
      if (swap.patch!['subs'] == null) subs.add(id);
    }
  }
  return {ExerciseField.note: notes, ExerciseField.subs: subs};
}

bool _isOtherName(String a, String b) => _letters(a) != _letters(b);

String _letters(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '');
