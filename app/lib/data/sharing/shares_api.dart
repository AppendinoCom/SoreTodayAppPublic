import '../sync/account_http.dart';

/// A public link the lifter made (`/v1/shares`, ADR 0004).
class PublicLink {
  const PublicLink({
    required this.id,
    required this.url,
    required this.name,
    required this.isProgram,
    required this.listed,
    required this.updatedAt,
    this.programId,
    this.routineIds = const [],
    this.folderId,
  });

  factory PublicLink.fromJson(Map<String, Object?> json) {
    final source = (json['source'] as Map?)?.cast<String, Object?>() ?? {};
    return PublicLink(
      id: json['id']! as String,
      url: json['url']! as String,
      name: json['name']! as String,
      isProgram: json['kind'] == 'program',
      listed: json['listed'] == true,
      updatedAt: DateTime.parse(json['updated_at']! as String),
      programId: source['program_id'] as String?,
      routineIds: [
        ...(source['routine_ids'] as List? ?? const []).whereType<String>(),
      ],
      folderId: source['folder_id'] as String?,
    );
  }

  final String id;
  final String url;
  final String name;
  final bool isProgram;
  final bool listed;
  final DateTime updatedAt;
  final String? programId;
  final List<String> routineIds;
  final String? folderId;

  /// Whether this link was made of [source].
  bool isOf(LinkSource source) => switch (source) {
    ProgramSource(:final id) => programId == id,
    FolderSource(:final id) => folderId == id,
    RoutinesSource(:final ids) =>
      programId == null &&
          folderId == null &&
          ({...routineIds}.length == ids.length &&
              routineIds.every(ids.contains)),
  };
}

/// What a link is made of.
sealed class LinkSource {
  const LinkSource();

  Map<String, Object?> toJson();
}

class ProgramSource extends LinkSource {
  const ProgramSource(this.id);

  final String id;

  @override
  Map<String, Object?> toJson() => {'program_id': id};
}

class RoutinesSource extends LinkSource {
  const RoutinesSource(this.ids);

  final Set<String> ids;

  @override
  Map<String, Object?> toJson() => {'routine_ids': ids.toList()};
}

class FolderSource extends LinkSource {
  const FolderSource(this.id);

  final String id;

  @override
  Map<String, Object?> toJson() => {'folder_id': id};
}

/// The lifter's public links on their server.
abstract interface class SharesApi {
  Future<List<PublicLink>> list();

  Future<PublicLink> create(LinkSource source, {String? name});

  Future<PublicLink> setListed(String id, {required bool listed});

  Future<PublicLink> refresh(String id);

  Future<void> revoke(String id);
}

class HttpSharesApi implements SharesApi {
  HttpSharesApi(this._http);

  final AccountHttp _http;

  @override
  Future<List<PublicLink>> list() async {
    final json = await _http.call('GET', 'v1/shares');
    return [
      for (final share
          in (json['shares']! as List).cast<Map<String, Object?>>())
        PublicLink.fromJson(share),
    ];
  }

  @override
  Future<PublicLink> create(LinkSource source, {String? name}) async =>
      PublicLink.fromJson(
        await _http.call(
          'POST',
          'v1/shares',
          body: {'source': source.toJson(), 'name': ?name, 'listed': false},
        ),
      );

  @override
  Future<PublicLink> setListed(String id, {required bool listed}) async =>
      PublicLink.fromJson(
        await _http.call('PATCH', 'v1/shares/$id', body: {'listed': listed}),
      );

  @override
  Future<PublicLink> refresh(String id) async =>
      PublicLink.fromJson(await _http.call('POST', 'v1/shares/$id/refresh'));

  @override
  Future<void> revoke(String id) => _http.call('DELETE', 'v1/shares/$id');
}
