import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/sharing/shared_plan_reader.dart';
import 'package:soretoday/data/sharing/sharing_providers.dart';
import 'package:soretoday/domain/export/share_link.dart';
import 'package:soretoday/features/program/sharing/shared_link_page.dart';

void main() {
  test('a link that cannot be read fails once and stays failed', () async {
    // Riverpod retries a failed provider by default; the page then kept
    // loading through every retry instead of saying what went wrong.
    var reads = 0;
    final container = ProviderContainer(
      overrides: [
        sharedPlanReaderProvider.overrideWithValue((link) async {
          reads++;
          throw const SharedLinkFailure(SharedLinkProblem.unreachable);
        }),
      ],
    );
    addTearDown(container.dispose);
    final link = parseShareLink('http://localhost:5173/p/f5zjj9xqt3')!;
    final sub = container.listen(sharedPlanProvider(link), (_, _) {});
    addTearDown(sub.close);

    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(sub.read(), isA<AsyncError<Object?>>());
    expect(reads, 1);
  });
}
