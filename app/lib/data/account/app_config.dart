/// Where this build's account lives, given at build time:
///
/// ```sh
/// flutter run \
///   --dart-define=SUPABASE_URL=https://<ref>.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=<anon key> \
///   --dart-define=API_BASE_URL=https://<api host>
/// ```
///
/// A build without them has no account: everything stays on the device and
/// the account section says sign-in is not set up in this build.
class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.apiBaseUrl,
  });

  factory AppConfig.fromEnvironment() => const AppConfig(
    supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
    apiBaseUrl: String.fromEnvironment('API_BASE_URL'),
  );

  static const none = AppConfig(
    supabaseUrl: '',
    supabaseAnonKey: '',
    apiBaseUrl: '',
  );

  /// Where a sign-in in the browser or a link from the e-mail returns to.
  static const loginCallback = 'com.techcloud.soretoday://login-callback';

  final String supabaseUrl;
  final String supabaseAnonKey;
  final String apiBaseUrl;

  bool get hasAccounts =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      apiBaseUrl.isNotEmpty;
}
