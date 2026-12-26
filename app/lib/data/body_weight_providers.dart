import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../domain/body_weight/body_weight.dart';
import '../domain/health/health_body.dart';
import 'body_weight_repository.dart';
import 'health/health_body_repository.dart';
import 'providers.dart';

final bodyWeightRepositoryProvider = Provider(
  (ref) => BodyWeightRepository(ref.watch(databaseProvider)),
);

/// Makes the id of a new weigh-in; a test puts its own here.
final weighInIdProvider = Provider<String Function()>(
  (ref) =>
      () => 'bw-${const Uuid().v7()}',
);

/// Every weigh-in in the app's own table (typed, restored, synced), oldest
/// first, kept current as they change.
final typedWeighInsProvider = StreamProvider<List<WeighIn>>((ref) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(bodyWeightRepositoryProvider);
  yield await repository.all();
  await for (final _ in repository.changes()) {
    yield await repository.all();
  }
});

final healthBodyRepositoryProvider = Provider(
  (ref) => HealthBodyRepository(ref.watch(databaseProvider)),
);

/// The body samples read from the health store, oldest first, kept
/// current; empty while the body is not read.
final healthBodySamplesProvider = StreamProvider<List<HealthBodySample>>((
  ref,
) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(healthBodyRepositoryProvider);
  yield await repository.all();
  await for (final _ in repository.changes()) {
    yield await repository.all();
  }
});

/// The lifter's weight day by day, oldest first: typed weigh-ins, and the
/// health store's on days without one (`mergedWeighIns`). Whatever needs
/// the body weight reads it here.
final weighInsProvider = FutureProvider<List<WeighIn>>((ref) async {
  final typed = await ref.watch(typedWeighInsProvider.future);
  final samples = await ref.watch(healthBodySamplesProvider.future);
  return mergedWeighIns(typed, samples);
});

/// The lifter's latest weigh-in, or `null` before the first one or while
/// loading; typed or from the health store. Body-weight exercises can read
/// the lifter's weight from here (`latestBodyWeightProvider` →
/// `WeighIn.kilograms`).
final latestBodyWeightProvider = Provider<WeighIn?>((ref) {
  final weighIns = ref.watch(weighInsProvider).value;
  return weighIns == null || weighIns.isEmpty ? null : weighIns.last;
});
