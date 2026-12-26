import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cardio/activity_choice.dart';
import '../domain/cardio/cardio_modality.dart';
import '../domain/cardio/free_session.dart';
import '../domain/cardio/cardio_block.dart';
import '../domain/cardio/cardio_template.dart';
import '../domain/cardio/start_choice.dart';
import '../domain/cardio/session_goal.dart';
import 'cardio_providers.dart';
import 'gym_providers.dart';
import 'providers.dart';

/// The cardio activities the lifter can start freely: the current gym's
/// first, then those needing no equipment, then the rest; the ones done
/// lately lead their group.
final activityOptionsProvider = Provider<List<ActivityOption>>((ref) {
  final gym = ref.watch(activeGymProvider);
  final history = ref.watch(cardioActivitiesProvider);
  final recent = <CardioModality>[];
  for (final activity in history.reversed) {
    if (!recent.contains(activity.modality)) recent.add(activity.modality);
  }
  final skipped = ref.watch(cardioPrefsProvider).value?.skipped ?? const {};
  return activityOptions(gym?.items, recent: recent, skipped: skipped);
});

/// The goal each activity was last started with.
final lastSessionGoalsProvider =
    AsyncNotifierProvider<LastSessionGoalsController, LastSessionGoals>(
      LastSessionGoalsController.new,
    );

class LastSessionGoalsController extends AsyncNotifier<LastSessionGoals> {
  @override
  Future<LastSessionGoals> build() async {
    ref.watch(dataEpochProvider);
    final all = await ref.watch(settingsRepositoryProvider).all();
    return LastSessionGoals.fromJson(all[LastSessionGoals.key]);
  }

  Future<void> remember(CardioModality modality, SessionGoal goal) async {
    final goals = (state.value ?? const LastSessionGoals()).withGoal(
      modality,
      goal,
    );
    state = AsyncData(goals);
    await ref
        .read(settingsRepositoryProvider)
        .put(LastSessionGoals.key, goals.toJson());
  }
}

/// Starts a free session on [modality] towards [goal] as a workout of its
/// own called [name], remembers the goal for next time and gives back the
/// workout's id.
typedef StartFreeCardio = Future<String> Function(
  CardioModality modality,
  SessionGoal goal,
  String name,
);

final startFreeCardioProvider = Provider<StartFreeCardio?>((ref) {
  final start = ref.watch(startCardioSessionProvider);
  if (start == null) return null;
  return (modality, goal, name) async {
    final id = await start(freeCardioSession(modality, goal), name);
    await ref.read(lastSessionGoalsProvider.notifier).remember(modality, goal);
    return id;
  };
});

/// How each activity was last started (Just go, a goal, guided).
final lastStartChoicesProvider =
    AsyncNotifierProvider<LastStartChoicesController, LastStartChoices>(
      LastStartChoicesController.new,
    );

class LastStartChoicesController extends AsyncNotifier<LastStartChoices> {
  @override
  Future<LastStartChoices> build() async {
    ref.watch(dataEpochProvider);
    final all = await ref.watch(settingsRepositoryProvider).all();
    return LastStartChoices.fromJson(all[LastStartChoices.key]);
  }

  Future<void> remember(CardioModality modality, StartChoice choice) async {
    final choices = (state.value ?? const LastStartChoices()).withChoice(
      modality,
      choice,
    );
    state = AsyncData(choices);
    await ref
        .read(settingsRepositoryProvider)
        .put(LastStartChoices.key, choices.toJson());
  }
}

/// The choice an activity's start sheet opens on: the last one, else
/// the last goal from before there were ways.
final startChoiceOfProvider = Provider.family<StartChoice, CardioModality>((
  ref,
  modality,
) {
  final choices = ref.watch(lastStartChoicesProvider).value;
  final goals = ref.watch(lastSessionGoalsProvider).value;
  return (choices ?? const LastStartChoices()).of(
    modality,
    earlierGoal: goals?.goals[modality],
  );
});

/// Starts the session [blocks] make on [modality], built from [template],
/// as a workout of its own called [name] and gives back the workout's id.
typedef StartBuiltCardio = Future<String> Function(
  CardioModality modality,
  CardioTemplate template,
  List<CardioBlock> blocks,
  String name,
);

final startBuiltCardioProvider = Provider<StartBuiltCardio?>((ref) {
  final start = ref.watch(startCardioSessionProvider);
  if (start == null) return null;
  return (modality, template, blocks, name) =>
      start(builtSession(template, modality, blocks), name);
});
