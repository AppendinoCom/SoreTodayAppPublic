import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/media/youtube.dart';

/// `--dart-define=EXERCISE_MEDIA=off` builds the app without the stills of
/// YouTube videos: no picture of theirs, no request. Links to the videos
/// stay.
const _buildSwitch = String.fromEnvironment('EXERCISE_MEDIA');

/// Whether this build shows the stills of YouTube videos.
final videoStillsBuiltInProvider = Provider<bool>(
  (ref) => _buildSwitch.trim().toLowerCase() != 'off',
);

/// The address of the still of the YouTube video [link] points to; `null`
/// for any other link and in a build without them.
String? watchVideoStill(WidgetRef ref, String? link, {bool small = false}) {
  if (!ref.watch(videoStillsBuiltInProvider)) return null;
  final id = youtubeVideoId(link);
  return id == null ? null : youtubeThumbnailUrl(id, small: small);
}
