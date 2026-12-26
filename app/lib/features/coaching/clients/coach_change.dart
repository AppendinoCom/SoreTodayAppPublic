import 'package:material_ui/material_ui.dart';

import '../../../data/sync/account_http.dart';
import '../../../domain/sync/sync_status.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';

/// What to tell the coach when the server refused or could not be reached.
String coachFailure(AppLocalizations l10n, Object error) {
  if (error is! SyncFailure) return l10n.coachSaveFailed;
  if (error.problem == SyncProblem.offline) return l10n.coachOfflineChange;
  return switch (error.code) {
    'member_not_found' => l10n.coachMemberNotFound,
    'invalid_member_id' => l10n.coachMemberInvalid,
    'own_member_id' => l10n.coachMemberSelf,
    'request_exists' => l10n.coachRequestExists,
    'client_already_managed' => l10n.coachMemberHasCoach,
    'coaching_cycle' => l10n.coachCycle,
    'request_not_pending' => l10n.coachRequestGone,
    _ => l10n.coachSaveFailed,
  };
}

/// Runs [change] against the server; tells the coach [done] when it went
/// through, or why it did not. Gives whether it went through.
Future<bool> runCoachChange(
  BuildContext context,
  Future<void> Function() change, {
  String? done,
}) async {
  final notices = Notices.of(context);
  final l10n = AppLocalizations.of(context);
  try {
    await change();
  } on Object catch (error) {
    notices.show(coachFailure(l10n, error));
    return false;
  }
  if (done != null) notices.show(done);
  return true;
}
