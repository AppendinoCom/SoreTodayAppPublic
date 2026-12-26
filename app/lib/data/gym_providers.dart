import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../domain/gym/gym.dart';
import '../domain/gym/gym_for_today.dart';
import '../domain/settings/app_prefs.dart';
import '../domain/week_plan/calendar_day.dart';
import 'gym_repository.dart';
import 'prefs_provider.dart';
import 'providers.dart';

final gymRepositoryProvider = Provider(
  (ref) => GymRepository(ref.watch(databaseProvider)),
);

/// Makes the id of a new gym; a test puts its own here.
final gymIdProvider = Provider<String Function()>(
  (ref) =>
      () => 'gym-${const Uuid().v7()}',
);

/// The lifter's gyms in their order, kept current as they change.
final gymsProvider = AsyncNotifierProvider<GymsController, List<Gym>>(
  GymsController.new,
);

/// The gym the lifter usually trains at, or `null` when they have none or
/// it is still loading.
final usualGymProvider = Provider<Gym?>((ref) {
  final activeId = ref.watch(
    prefsProvider.select((prefs) => prefs.value?.activeGymId),
  );
  final gyms = ref.watch(gymsProvider).value ?? const <Gym>[];
  return gyms.firstWhereOrNull((gym) => gym.id == activeId);
});

/// Where the lifter trains today only, when they said so for today; see
/// [GymForToday]. Lapses on its own the next day.
final gymForTodayProvider = Provider<GymForToday?>((ref) {
  final chosen = ref.watch(
    prefsProvider.select((prefs) => prefs.value?.gymForToday),
  );
  final today = CalendarDay.of(ref.watch(clockProvider)());
  return chosen != null && chosen.isFor(today) ? chosen : null;
});

/// The gym the lifter trains at now: the one chosen for today, else their
/// usual one; `null` when they have none or it is still loading. Without
/// one no exercise is ruled out.
final activeGymProvider = Provider<Gym?>((ref) {
  final today = ref.watch(gymForTodayProvider);
  if (today != null) {
    final travel = today.travelGym;
    if (travel != null) return travel;
    final gyms = ref.watch(gymsProvider).value ?? const <Gym>[];
    final chosen = gyms.firstWhereOrNull((gym) => gym.id == today.gymId);
    if (chosen != null) return chosen;
  }
  return ref.watch(usualGymProvider);
});

class GymsController extends AsyncNotifier<List<Gym>> {
  GymRepository get _repository => ref.read(gymRepositoryProvider);

  @override
  Future<List<Gym>> build() {
    ref.watch(dataEpochProvider);
    return ref.watch(gymRepositoryProvider).all();
  }

  /// A gym that is not saved yet, with an id of its own.
  Gym draft({String name = '', Set<String> equipment = const {}}) =>
      Gym(id: ref.read(gymIdProvider)(), name: name, equipment: equipment);

  /// Saves a gym, new or edited. The lifter's first gym becomes the one
  /// they train at.
  Future<void> save(Gym gym) async {
    final isFirst = (await future).isEmpty;
    await _repository.save(gym);
    await _reload();
    if (isFirst) await setActive(gym.id);
  }

  /// Saves a copy of [gym] under [name] and gives it back.
  Future<Gym> duplicate(Gym gym, {required String name}) async {
    final copy = gym.copyWith(id: ref.read(gymIdProvider)(), name: name);
    await save(copy);
    return copy;
  }

  /// Deletes a gym. When it was the one the lifter trains at, the first
  /// of the others takes its place.
  Future<void> delete(String id) async {
    await _repository.delete(id);
    final left = await _reload();
    final prefs = await ref.read(prefsProvider.future);
    if (prefs.activeGymId == id) await setActive(left.firstOrNull?.id);
  }

  Future<void> reorder(List<String> ids) async {
    await _repository.reorder(ids);
    await _reload();
  }

  /// Says which gym the lifter usually trains at; `null` is none. A gym
  /// chosen for today alone gives way to it.
  Future<void> setActive(String? id) => ref.read(prefsProvider.notifier).setAll(
    {AppPrefs.keyActiveGym: id, AppPrefs.keyGymForToday: null},
  );

  /// Trains at the gym [id] today only; the usual gym, or `null`, goes back
  /// to it.
  Future<void> setForToday(String? id) async {
    final prefs = await ref.read(prefsProvider.future);
    final isUsual = id == null || id == prefs.activeGymId;
    await _setToday(isUsual ? null : GymForToday(day: _today, gymId: id));
  }

  /// Trains at a travelling gym made from [preset] today only, called
  /// [name].
  Future<void> travelToday(GymPreset preset, String name) =>
      _setToday(GymForToday(day: _today, travel: preset, name: name));

  CalendarDay get _today => CalendarDay.of(ref.read(clockProvider)());

  Future<void> _setToday(GymForToday? choice) => ref
      .read(prefsProvider.notifier)
      .set(AppPrefs.keyGymForToday, choice?.toJson());

  Future<List<Gym>> _reload() async {
    final gyms = await _repository.all();
    state = AsyncData(gyms);
    return gyms;
  }
}
