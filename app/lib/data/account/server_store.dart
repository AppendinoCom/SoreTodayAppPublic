import '../../domain/account/data_home.dart';
import '../settings_repository.dart';

/// The setting that keeps where the lifter's data lives; this phone's
/// alone, never synced (`deviceOnlySettings`).
const dataHomeKey = 'account.dataHome';

/// Keeps the lifter's choice of server on this phone, next to the account
/// the data belongs to.
class ServerStore {
  ServerStore(this._settings);

  final SettingsRepository _settings;

  /// The kept choice; `null` before the lifter made one.
  Future<DataHomeChoice?> load() async =>
      DataHomeChoice.fromJson((await _settings.all())[dataHomeKey]);

  Future<void> save(DataHomeChoice choice) =>
      _settings.put(dataHomeKey, choice.toJson());
}
