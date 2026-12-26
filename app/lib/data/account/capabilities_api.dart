import '../../domain/account/account_capabilities.dart';
import '../sync/account_http.dart';

/// What the signed-in account may do on its server
/// (`GET /v1/account/capabilities`, never locked).
Future<AccountCapabilities> fetchCapabilities(AccountHttp http) async =>
    AccountCapabilities.fromJson(
      await http.call('GET', 'v1/account/capabilities'),
    );
