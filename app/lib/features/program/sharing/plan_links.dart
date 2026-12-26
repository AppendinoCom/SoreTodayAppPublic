import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../app/routes.dart';
import '../../../domain/coaching/invite_link.dart';
import '../../../domain/export/share_link.dart';

/// Opens a shared plan when the app is opened with a link to one
/// (`com.techcloud.soretoday://plan?link=…`, and later the page itself as a
/// universal link), at launch and while the app runs.
void keepPlanLinks(ProviderContainer container, {Stream<Uri>? links}) {
  final stream = links ?? AppLinks().uriLinkStream;
  stream.listen((uri) => unawaited(openPlanLink(container, uri)));
}

Future<void> openPlanLink(ProviderContainer container, Uri uri) async {
  final link = parseShareLink(uri.toString());
  // A coach's invite comes on the same scheme (docs/adr/0005).
  final invite = link == null ? parseInviteToken(uri.toString()) : null;
  if (link == null && invite == null) return;
  // At launch the link may come before the first screen is up.
  await WidgetsBinding.instance.endOfFrame;
  final router = container.read(routerProvider);
  unawaited(
    router.push(
      link != null
          ? sharedPlanRoute(link.page.toString())
          : inviteRoute(invite!),
    ),
  );
}
