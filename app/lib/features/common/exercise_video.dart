import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/media/youtube.dart';

/// Opens a link outside the app; a test puts its own here.
final openLinkProvider = Provider<Future<bool> Function(Uri link)>(
  (ref) =>
      (link) => launchUrl(link, mode: LaunchMode.externalApplication),
);

/// Opens an exercise's video in YouTube or the browser. Says whether there
/// was a link to open and it went through.
Future<bool> openExerciseVideo(WidgetRef ref, String? videoUrl) async {
  final link = webUri(videoUrl);
  if (link == null) return false;
  try {
    return await ref.read(openLinkProvider)(link);
  } on Object {
    return false;
  }
}
