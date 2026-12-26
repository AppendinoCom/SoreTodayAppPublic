import 'package:flutter/widgets.dart';

import '../common/layout/window_shape.dart';

/// Whether a set's last time has a column of its own beside the target, as
/// an exercise as wide as a tall window has room for; elsewhere it stands
/// under the target.
bool hasLastTimeColumn(BuildContext context) =>
    WindowShape.of(context) == WindowShape.tall;
