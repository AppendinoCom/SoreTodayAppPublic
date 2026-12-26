import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../hosted/hosted.dart';
import 'hosted_part.dart';

export 'hosted_part.dart';

/// What only the hosted app has. Tests of the app itself put
/// [NoHostedPart] here, so they hold in a copy without it as well.
final hostedPartProvider = Provider<HostedPart>((ref) => hostedPart);
