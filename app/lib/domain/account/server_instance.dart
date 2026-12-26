/// A Sore Today server the app can keep its account on (ADR 0003): what
/// `GET /v1/instance` says about it, checked, plus the address it was read
/// from. Everything here is untrusted input until [readInstance] says so.
library;

/// The contract versions this app can work with (`api_version`).
const minApiVersion = 1;
const maxApiVersion = 1;

/// Sign-in methods a server may offer; the app shows only these.
const knownSignInMethods = {'email', 'apple', 'google'};

/// Why an address cannot be used as a server.
enum InstanceProblem {
  /// Nothing to read: an empty field.
  empty,

  /// Not an address at all.
  invalid,

  /// `http` to anything but this device (or a document naming such an
  /// address).
  insecure,

  /// No answer, or no Sore Today server answering.
  unreachable,

  /// The server speaks a newer contract than this app knows.
  tooNew,

  /// The server is older than this app supports.
  tooOld,

  /// The server does not let the app sign in (no public key).
  noSignIn,
}

class InstanceFailure implements Exception {
  const InstanceFailure(this.problem);

  final InstanceProblem problem;

  @override
  String toString() => 'InstanceFailure($problem)';
}

/// Whether [host] is this device: the one place plain `http` is allowed,
/// so a server running next to the app can be tried.
bool isLoopbackHost(String host) =>
    host == 'localhost' || host == '127.0.0.1' || host == '::1';

/// `https`, or `http` to this device only.
bool isAllowedServerUrl(Uri uri) =>
    uri.host.isNotEmpty &&
    (uri.scheme == 'https' ||
        (uri.scheme == 'http' && isLoopbackHost(uri.host)));

/// The server's API base from what the lifter typed: `https://` is added
/// when there is no scheme (`http://` for this device), a trailing slash,
/// query and fragment are dropped. Throws [InstanceFailure].
Uri parseServerAddress(String input) {
  final text = input.trim();
  if (text.isEmpty) throw const InstanceFailure(InstanceProblem.empty);
  final withScheme = text.contains('://') ? text : 'https://$text';
  final parsed = Uri.tryParse(withScheme);
  if (parsed == null || parsed.host.isEmpty || text.contains(' ')) {
    throw const InstanceFailure(InstanceProblem.invalid);
  }
  var uri = parsed;
  if (!text.contains('://') && isLoopbackHost(uri.host)) {
    uri = uri.replace(scheme: 'http');
  }
  if (uri.scheme != 'https' && uri.scheme != 'http') {
    throw const InstanceFailure(InstanceProblem.invalid);
  }
  if (!isAllowedServerUrl(uri)) {
    throw const InstanceFailure(InstanceProblem.insecure);
  }
  final path = uri.path.replaceAll(RegExp(r'/+$'), '');
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    path: path,
  );
}

/// A checked server: where its API is, how to sign in to it and what to
/// call it.
class ServerInstance {
  const ServerInstance({
    required this.api,
    required this.name,
    required this.authUrl,
    required this.publishableKey,
    required this.signInMethods,
    this.webUrl,
    this.accountUrl,
    this.sourceUrl,
  });

  final Uri api;
  final String name;

  /// Supabase Auth of the server.
  final Uri authUrl;

  /// Public by design: the app signs in with it.
  final String publishableKey;

  /// What the server lets the app sign in with, of [knownSignInMethods].
  final Set<String> signInMethods;

  /// The server's web.
  final Uri? webUrl;

  /// Where the lifter manages the account on this server.
  final Uri? accountUrl;

  /// The source code of the server's version (AGPL-3.0).
  final Uri? sourceUrl;

  /// What the lifter recognises the server by: its host (and port).
  String get host => api.hasPort ? '${api.host}:${api.port}' : api.host;

  Map<String, Object?> toJson() => {
    'api': api.toString(),
    'name': name,
    'auth_url': authUrl.toString(),
    'publishable_key': publishableKey,
    'sign_in': signInMethods.toList(),
    'web_url': webUrl?.toString(),
    'account_url': accountUrl?.toString(),
    'source_url': sourceUrl?.toString(),
  };

  /// A copy kept on this device; `null` when it does not read as one (an
  /// older or damaged value), so the app falls back to its default.
  static ServerInstance? fromJson(Object? json) {
    if (json is! Map) return null;
    final api = _url(json['api']);
    final auth = _url(json['auth_url']);
    final name = json['name'];
    final key = json['publishable_key'];
    final methods = json['sign_in'];
    if (api == null || auth == null || name is! String || key is! String) {
      return null;
    }
    return ServerInstance(
      api: api,
      name: name,
      authUrl: auth,
      publishableKey: key,
      signInMethods: methods is List
          ? methods.whereType<String>().toSet()
          : const {'email'},
      webUrl: _url(json['web_url']),
      accountUrl: _url(json['account_url']),
      sourceUrl: _url(json['source_url']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ServerInstance &&
      other.api == api &&
      other.name == name &&
      other.authUrl == authUrl &&
      other.publishableKey == publishableKey &&
      other.signInMethods.length == signInMethods.length &&
      other.signInMethods.containsAll(signInMethods);

  @override
  int get hashCode => Object.hash(api, name, authUrl, publishableKey);
}

/// Checks the document of `GET /v1/instance` that [api] answered with.
/// Throws [InstanceFailure] for anything the app will not connect to.
ServerInstance readInstance(Object? json, Uri api) {
  if (json is! Map) throw const InstanceFailure(InstanceProblem.unreachable);
  final version = json['api_version'];
  final auth = json['auth'];
  final urls = json['urls'];
  final name = json['name'];
  if (version is! int || auth is! Map || name is! String || name.isEmpty) {
    throw const InstanceFailure(InstanceProblem.unreachable);
  }
  if (version > maxApiVersion) {
    throw const InstanceFailure(InstanceProblem.tooNew);
  }
  if (version < minApiVersion) {
    throw const InstanceFailure(InstanceProblem.tooOld);
  }
  final key = auth['publishable_key'];
  if (auth['kind'] != 'supabase' || key is! String || key.isEmpty) {
    throw const InstanceFailure(InstanceProblem.noSignIn);
  }
  final authUrl = _checked(auth['url']);
  if (authUrl == null) throw const InstanceFailure(InstanceProblem.noSignIn);
  final links = urls is Map ? urls : const <Object?, Object?>{};
  final providers = auth['providers'];
  return ServerInstance(
    api: api,
    name: name.trim(),
    authUrl: authUrl,
    publishableKey: key,
    signInMethods: {
      if (providers is List)
        for (final method in providers.whereType<String>())
          if (knownSignInMethods.contains(method)) method,
    },
    webUrl: _checked(links['web']),
    accountUrl: _checked(links['account']),
    sourceUrl: _checked(links['source']),
  );
}

/// An address from the server's document: absent is fine, anything but
/// `https` (or `http` to this device) makes the whole server refused.
Uri? _checked(Object? value) {
  if (value == null) return null;
  final uri = _url(value);
  if (uri == null) throw const InstanceFailure(InstanceProblem.unreachable);
  if (!isAllowedServerUrl(uri)) {
    throw const InstanceFailure(InstanceProblem.insecure);
  }
  return uri;
}

Uri? _url(Object? value) {
  if (value is! String || value.isEmpty) return null;
  final uri = Uri.tryParse(value);
  return uri == null || uri.host.isEmpty ? null : uri;
}
