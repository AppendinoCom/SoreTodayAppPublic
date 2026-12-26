import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/routes.dart';
import '../../data/providers.dart';
import '../../domain/live_activity/live_activity_link.dart';

/// Opens the workout a tap on the lock screen's Live Activity names, at
/// launch and while the app runs; a workout gone or finished leaves the
/// app on Today (its activity ends with the state published next).
void keepLiveActivityLinks(ProviderContainer container, {Stream<Uri>? links}) {
  final stream = links ?? AppLinks().uriLinkStream;
  stream.listen((uri) => unawaited(openLiveActivityLink(container, uri)));
}

Future<void> openLiveActivityLink(ProviderContainer container, Uri uri) async {
  final id = workoutIdOfLink(uri);
  if (id == null) return;
  final workout = await container.read(workoutRepositoryProvider).find(id);
  // At launch the link may come before the first screen is up.
  await WidgetsBinding.instance.endOfFrame;
  final router = container.read(routerProvider);
  final target = linkTargetOf(
    workout,
    currentPath: router.state.uri.path,
    workoutPath: workoutRoute(id),
  );
  switch (target) {
    case LinkTarget.workout:
      unawaited(router.push(workoutRoute(id)));
    case LinkTarget.home:
      // The app opens as it is.
      break;
    case LinkTarget.stay:
      break;
  }
}
