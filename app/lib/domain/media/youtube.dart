// What the app needs to know about a YouTube link: which video it is and
// where its preview picture lives.

final _videoId = RegExp(r'^[A-Za-z0-9_-]{11}$');

final _scheme = RegExp('^[A-Za-z][A-Za-z0-9+-]*:');

const _hosts = {
  'youtube.com',
  'm.youtube.com',
  'music.youtube.com',
  'youtube-nocookie.com',
};

/// A link as a URI with a scheme, or `null` when it is not a web link.
Uri? webUri(String? link) {
  final trimmed = link?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  // `youtu.be/x` has no scheme and gets one; `mailto:x` has one and keeps it.
  final uri = Uri.tryParse(
    _scheme.hasMatch(trimmed) ? trimmed : 'https://$trimmed',
  );
  // A host without a dot (`hello`) is a typo, not a site.
  if (uri == null || !uri.host.contains('.')) return null;
  return uri.isScheme('http') || uri.isScheme('https') ? uri : null;
}

/// The id of the video a YouTube link points to: a `watch?v=`, `youtu.be`,
/// `embed`, `shorts` or `live` link, with or without a scheme. `null` for
/// anything else.
String? youtubeVideoId(String? link) {
  final uri = webUri(link);
  if (uri == null) return null;
  final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  String? candidate;
  if (host == 'youtu.be') {
    candidate = segments.firstOrNull;
  } else if (_hosts.contains(host)) {
    candidate =
        uri.queryParameters['v'] ??
        (segments.length >= 2 &&
                const {'embed', 'shorts', 'live', 'v'}.contains(segments[0])
            ? segments[1]
            : null);
  }
  return candidate != null && _videoId.hasMatch(candidate) ? candidate : null;
}

/// The preview picture of a YouTube video: 480 px wide, or 320 when
/// [small] (for lists).
String youtubeThumbnailUrl(String videoId, {bool small = false}) =>
    'https://img.youtube.com/vi/$videoId/${small ? 'mqdefault' : 'hqdefault'}.jpg';
