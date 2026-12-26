import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cardio/gps/gps_prefs.dart';
import '../domain/cardio/gps/gps_route.dart';
import '../domain/cardio/gps/location_source.dart';
import 'cardio_route_repository.dart';
import 'language_providers.dart';
import 'location/geolocator_source.dart';
import 'providers.dart';

/// The phone's location; a test puts a fake here. Read only while an
/// outing records with GPS, or to ask for access when the lifter turns it
/// on.
final locationSourceProvider = Provider<LocationSource>((ref) {
  // The notification is shown by the system, without a widget to ask.
  final l10n = ref.watch(appTextsProvider);
  return GeolocatorSource(
    notificationTitle: l10n.gpsNotificationTitle,
    notificationText: l10n.gpsNotificationText,
  );
});

final cardioRouteRepositoryProvider = Provider(
  (ref) => CardioRouteRepository(ref.watch(databaseProvider)),
);

/// The routes of one workout by exercise id, read when a screen shows
/// them (a route is written once, when its outing ends).
final workoutRoutesProvider = FutureProvider.autoDispose
    .family<Map<String, GpsRoute>, String>((ref, workoutId) {
      ref.watch(dataEpochProvider);
      return ref.watch(cardioRouteRepositoryProvider).ofWorkout(workoutId);
    });

/// How many routes this phone keeps; invalidated when they are deleted.
final routeCountProvider = FutureProvider.autoDispose<int>((ref) {
  ref.watch(dataEpochProvider);
  return ref.watch(cardioRouteRepositoryProvider).count();
});

/// This phone's GPS settings.
final gpsPrefsProvider = AsyncNotifierProvider<GpsPrefsController, GpsPrefs>(
  GpsPrefsController.new,
);

class GpsPrefsController extends AsyncNotifier<GpsPrefs> {
  @override
  Future<GpsPrefs> build() async {
    ref.watch(dataEpochProvider);
    final all = await ref.watch(settingsRepositoryProvider).all();
    return GpsPrefs.fromJson(all[GpsPrefs.key]);
  }

  Future<void> save(GpsPrefs prefs) async {
    state = AsyncData(prefs);
    await ref
        .read(settingsRepositoryProvider)
        .put(GpsPrefs.key, prefs.toJson());
  }
}
