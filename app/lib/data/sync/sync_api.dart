import 'package:http/http.dart' as http;

import '../../domain/sync/erased_part.dart';
import '../../domain/sync/sync_collection.dart';
import '../../domain/sync/sync_rows.dart';
import 'account_http.dart';

export 'account_http.dart' show SessionTokens, SyncFailure;

/// The account's server, as the sync and the account screen use it.
abstract interface class SyncApi {
  Future<PushAnswer> push(List<SyncRow> rows);

  Future<PullPage> pull(int cursor, {int limit});

  /// Erases on the server the content of what is deleted there of [parts].
  Future<void> erase(Set<ErasedPart> parts);

  /// Deletes the account with everything it holds on the server. `false`
  /// when the server could not delete the sign-in itself, with its e-mail
  /// address: that stays until its owner removes it.
  Future<bool> deleteAccount();
}

/// [SyncApi] over HTTP: `POST /v1/sync/push`, `GET /v1/sync/pull`,
/// `POST /v1/sync/erase`, `DELETE /v1/account`, with the account's token as a bearer. A refused
/// token is renewed once and the call made again.
class HttpSyncApi implements SyncApi {
  HttpSyncApi({
    required Uri baseUrl,
    required SessionTokens tokens,
    required http.Client client,
    Duration timeout = const Duration(seconds: 30),
  }) : this.over(
         AccountHttp(
           baseUrl: baseUrl,
           tokens: tokens,
           client: client,
           timeout: timeout,
         ),
       );

  /// Sync calls through an [AccountHttp] shared with the account's other
  /// calls.
  HttpSyncApi.over(this._http);

  final AccountHttp _http;

  @override
  Future<PushAnswer> push(List<SyncRow> rows) async {
    final body = <String, List<Map<String, Object?>>>{};
    for (final row in rows) {
      (body[row.collection.wireName] ??= []).add(row.toWire());
    }
    final json = await _http.call('POST', 'v1/sync/push', body: {'rows': body});
    return PushAnswer(
      rejected: [
        for (final item
            in (json['rejected'] as List? ?? const [])
                .cast<Map<String, Object?>>())
          if (SyncCollection.ofWire(item['collection'] as String)
              case final collection?)
            _rejection(collection, item),
      ],
    );
  }

  @override
  Future<PullPage> pull(int cursor, {int limit = 1000}) async {
    final json = await _http.call(
      'GET',
      'v1/sync/pull',
      query: {'cursor': '$cursor', 'limit': '$limit'},
    );
    final byCollection = (json['rows'] as Map? ?? const {})
        .cast<String, Object?>();
    final rows = [
      for (final collection in SyncCollection.values)
        for (final item
            in (byCollection[collection.wireName] as List? ?? const [])
                .cast<Map<String, Object?>>())
          SyncRow.fromWire(collection, item),
    ];
    return PullPage(
      rows: rows,
      cursor: (json['cursor'] as num).toInt(),
      hasMore: json['has_more'] == true,
    );
  }

  @override
  Future<void> erase(Set<ErasedPart> parts) => _http.call(
    'POST',
    'v1/sync/erase',
    body: {
      'parts': [for (final part in parts) part.name],
    },
  );

  @override
  Future<bool> deleteAccount() async {
    final answer = await _http.call('DELETE', 'v1/account');
    return answer['auth_user'] == 'deleted';
  }
}

Rejection _rejection(SyncCollection collection, Map<String, Object?> item) {
  final current = item['current'] as Map?;
  return Rejection(
    collection: collection,
    id: item['id']! as String,
    reason: RejectReason.ofWire(item['reason']! as String),
    current: current == null
        ? null
        : SyncRow.fromWire(collection, current.cast<String, Object?>()),
  );
}
