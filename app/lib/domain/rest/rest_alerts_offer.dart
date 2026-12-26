/// The setting that says this device already offered rest alerts, whatever
/// the answer. It belongs to the device: the permission is the phone's.
const restAlertsAskedKey = 'restAlerts.asked';

/// Whether to offer rest-timer alerts now. Only at a calm moment (the end
/// of the first start, a finished workout), never while sets are logged;
/// once per device, while the timer is on and the system does not let the
/// app notify yet.
bool shouldOfferRestAlerts({
  required bool wasAsked,
  required bool timerEnabled,
  required bool isGranted,
}) => !wasAsked && timerEnabled && !isGranted;
