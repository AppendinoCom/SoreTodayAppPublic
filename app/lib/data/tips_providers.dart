import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'progress_reference_repository.dart';
import 'providers.dart';
import 'tips_repository.dart';

/// Reads the training history the weight tips are counted from.
final tipsRepositoryProvider = Provider(
  (ref) => TipsRepository(ref.watch(databaseProvider)),
);

/// Stores where the progress of an exercise starts to count from.
final progressReferenceRepositoryProvider = Provider(
  (ref) => ProgressReferenceRepository(ref.watch(databaseProvider)),
);
