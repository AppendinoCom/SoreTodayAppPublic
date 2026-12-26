import '../export/share_link.dart';

final _token = RegExp(r'^[A-Za-z0-9_-]{10,200}$');

/// The secret of a coach's invite link (docs/adr/0005-coach-features.md):
/// the app's own `com.techcloud.soretoday://invite?token=<token>`, or the
/// web page `…/invite/<token>` the coach sent. `null` for anything else.
String? parseInviteToken(String text) {
  final uri = Uri.tryParse(text.trim());
  if (uri == null) return null;
  final String? token;
  if (uri.scheme == appLinkScheme) {
    token = uri.host == 'invite' ? uri.queryParameters['token'] : null;
  } else if (uri.scheme == 'https' || uri.scheme == 'http') {
    final segments = [
      for (final segment in uri.pathSegments)
        if (segment.isNotEmpty) segment,
    ];
    token = segments.length >= 2 && segments[segments.length - 2] == 'invite'
        ? segments.last
        : null;
  } else {
    token = null;
  }
  return token != null && _token.hasMatch(token) ? token : null;
}
