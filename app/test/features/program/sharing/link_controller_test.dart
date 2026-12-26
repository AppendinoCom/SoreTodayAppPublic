import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/sharing/shares_api.dart';
import 'package:soretoday/data/sharing/sharing_providers.dart';
import 'package:soretoday/features/program/sharing/link_controller.dart';

PublicLink _link(String id, {String? programId}) => PublicLink(
  id: id,
  url: 'http://localhost:5173/p/abcdefghjk',
  name: 'Basics',
  isProgram: programId != null,
  listed: false,
  updatedAt: DateTime.utc(2026, 12, 21),
  programId: programId,
);

class _Api implements SharesApi {
  _Api(this.known);

  final List<PublicLink> known;
  final made = <LinkSource>[];

  @override
  Future<List<PublicLink>> list() async => known;

  @override
  Future<PublicLink> create(LinkSource source, {String? name}) async {
    made.add(source);
    return _link('new');
  }

  @override
  Future<PublicLink> refresh(String id) async => _link(id);

  @override
  Future<void> revoke(String id) async {}

  @override
  Future<PublicLink> setListed(String id, {required bool listed}) async =>
      _link(id);
}

/// Stands for the account, whose state a sync changes.
final _syncs = NotifierProvider<_Syncs, int>(_Syncs.new);

class _Syncs extends Notifier<int> {
  @override
  int build() => 0;

  void run() => state++;
}

Future<LinkState> _settled(
  ProviderContainer container,
  LinkRequest request,
) async {
  final sub = container.listen(linkControllerProvider(request), (_, _) {});
  addTearDown(sub.close);
  for (var i = 0; i < 20 && sub.read() is LinkLoading; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return sub.read();
}

void main() {
  const request = LinkRequest(ProgramSource('own.p'), 'Block');

  ProviderContainer containerWith(
    SharesApi api, {
    required Future<void> Function() sync,
  }) {
    final container = ProviderContainer(
      overrides: [
        sharesApiProvider.overrideWithValue(api),
        syncBeforeLinkProvider.overrideWithValue(sync),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('a sync that changes the account does not stop the link', () async {
    // The sync changes another provider's state straight away; it once ran
    // while the link was being built, which Riverpod forbids, and the sheet
    // waited for ever.
    late ProviderContainer container;
    final api = _Api([]);
    container = containerWith(
      api,
      sync: () async => container.read(_syncs.notifier).run(),
    );
    final state = await _settled(container, request);
    expect(state, isA<LinkReady>());
    expect(container.read(_syncs), 1);
    expect(api.made, hasLength(1));
  });

  test('the link made before is shown, not a second one', () async {
    final api = _Api([_link('old', programId: 'own.p')]);
    final container = containerWith(api, sync: () async {});
    final state = await _settled(container, request);
    expect((state as LinkReady).link.id, 'old');
    expect(api.made, isEmpty);
  });

  test('a failure says so instead of waiting', () async {
    final container = containerWith(
      _Api([]),
      sync: () async => throw StateError('sync broke'),
    );
    expect(await _settled(container, request), isA<LinkFailed>());
  });
}
