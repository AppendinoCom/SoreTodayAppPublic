import '../account/server_instance.dart';

/// The scheme the app opens: sign-in comes back on it, and the web's
/// "Open in the app" sends `com.techcloud.soretoday://plan?link=<page>`.
const appLinkScheme = 'com.techcloud.soretoday';

final _slug = RegExp(r'^[a-z2-9]{10}$');

/// A public link to a shared plan (ADR 0004): the web page `…/p/<slug>`
/// of any Sore Today server.
class ShareLink {
  const ShareLink({required this.page, required this.slug});

  /// The page, without query or fragment.
  final Uri page;
  final String slug;

  /// Where the page's web says its API is.
  Uri get discovery => Uri(
    scheme: page.scheme,
    host: page.host,
    port: page.hasPort ? page.port : null,
    path: '/.well-known/soretoday.json',
  );

  @override
  bool operator ==(Object other) =>
      other is ShareLink && other.page == page && other.slug == slug;

  @override
  int get hashCode => Object.hash(page, slug);

  @override
  String toString() => 'ShareLink($page)';
}

/// Reads a link the lifter pasted or the app was opened with: the page
/// itself (with or without `https://`; a bare loopback address is `http`)
/// or the app's own
/// `com.techcloud.soretoday://plan?link=<page>`. `null` for anything else.
/// Plain `http` is taken only for this device, as for a server address.
ShareLink? parseShareLink(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty || trimmed.contains(' ')) return null;
  var uri = Uri.tryParse(trimmed);
  if (uri == null) return null;
  if (uri.scheme == appLinkScheme) {
    final inner = uri.host == 'plan' ? uri.queryParameters['link'] : null;
    if (inner == null) return null;
    return _pageLink(Uri.tryParse(inner));
  }
  if (!trimmed.contains('://')) {
    uri = Uri.tryParse('https://$trimmed');
    // As for a server address: a bare loopback address is the local stack,
    // which answers on plain http.
    if (uri != null && isLoopbackHost(uri.host)) {
      uri = uri.replace(scheme: 'http');
    }
  }
  return _pageLink(uri);
}

ShareLink? _pageLink(Uri? uri) {
  if (uri == null || !isAllowedServerUrl(uri)) return null;
  final segments = [
    for (final segment in uri.pathSegments)
      if (segment.isNotEmpty) segment,
  ];
  if (segments.length < 2 || segments[segments.length - 2] != 'p') {
    return null;
  }
  final slug = segments.last;
  if (!_slug.hasMatch(slug)) return null;
  return ShareLink(
    page: Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: '/${segments.join('/')}',
    ),
    slug: slug,
  );
}

/// The API base `/.well-known/soretoday.json` names, when it is one the
/// app may call: `https`, or `http` to this device.
Uri? apiOfDiscovery(Object? json) {
  if (json is! Map || json['api'] is! String) return null;
  final api = Uri.tryParse((json['api']! as String).trim());
  if (api == null || !isAllowedServerUrl(api)) return null;
  return api.replace(path: api.path.replaceAll(RegExp(r'/+$'), ''));
}
