import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/onboarding_providers.dart';

/// Opens the first start over [child] on a device that needs it, and
/// shows nothing of [child] until that is known, so a new lifter never
/// sees an empty home screen flash by first.
class OnboardingGate extends ConsumerWidget {
  const OnboardingGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final needed = ref.watch(onboardingNeededProvider);
    // A store that cannot be read is no reason to keep the app closed.
    if (needed.hasError) return child;
    // While it is worked out again, a value from before may be stale.
    if (needed.isLoading) return const SizedBox.expand();
    if (needed.value == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) GoRouter.of(context).go(onboardingRoute);
      });
    }
    return needed.value == false ? child : const SizedBox.expand();
  }
}
