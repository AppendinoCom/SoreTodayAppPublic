/// The pages of the public website the app points to, and the address
/// people write to. One place, so a page that moves is changed once.
abstract final class SiteLinks {
  static final Uri privacy = Uri.parse('https://soretoday.app/privacy');
  static final Uri terms = Uri.parse('https://soretoday.app/terms');
  static final Uri support = Uri.parse('https://soretoday.app/support');

  static const contactEmail = 'contact@soretoday.app';

  /// The demo account App Review and Google Play sign in to.
  static const reviewEmail = 'review@soretoday.app';

  /// An e-mail that reports the shared plan at [page]. Built by hand: a
  /// `Uri` query writes a space as `+`, which mail apps show as it is.
  static Uri reportPlan(Uri page) {
    final subject = Uri.encodeComponent('Report a shared plan');
    final body = Uri.encodeComponent('$page\n\nWhat is wrong with it: ');
    return Uri.parse('mailto:$contactEmail?subject=$subject&body=$body');
  }
}
