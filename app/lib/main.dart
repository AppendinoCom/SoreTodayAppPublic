import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'data/dev_seed.dart';
import 'data/exercise_photo_providers.dart';
import 'data/health/health_providers.dart';
import 'data/providers.dart';
import 'features/settings/account/account_start.dart';
import 'features/shell/workout_in_progress_bar.dart';
import 'features/program/sharing/plan_links.dart';
import 'features/workout/live_activity_link.dart';
import 'features/workout/rest/rest_lock_screen.dart';
import 'features/workout/watch/watch_link.dart';
import 'features/week_plan/week_plan.dart';
import 'features/wellness/wellness.dart'
    show keepCheckInReminderCurrent, keepWellnessSnapshots;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Android: draw behind the status and navigation bars, as on iOS.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final container = ProviderContainer();
  await seedForDevelopment(container);
  keepExerciseLibraryCurrent(container);
  keepExercisePhotosTidy(container);
  keepWorkoutReminderCurrent(container);
  keepCheckInReminderCurrent(container);
  keepHealthCurrent(container);
  await keepWatchCurrent(container);
  await startAccount(container);
  keepWellnessSnapshots(container);
  keepLiveActivityLinks(container);
  keepPlanLinks(container);
  keepRestOnLockScreen(container);
  keepWorkoutInProgressCurrent(container);
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SoreTodayApp(playLaunchAnimation: true),
    ),
  );
}
