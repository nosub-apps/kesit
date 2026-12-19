import 'package:kesit/settings/data/settings_store.dart';
import 'package:kesit/settings/domain/app_settings.dart';

class FakeSettingsStore implements SettingsStore {
  FakeSettingsStore({
    this.stored,
    this.failLoad = false,
    this.failSave = false,
  });

  AppSettings? stored;
  bool failLoad;
  bool failSave;

  @override
  Future<AppSettings?> load() async {
    if (failLoad) throw Exception('okuma hatasi');
    return stored;
  }

  @override
  Future<void> save(AppSettings settings) async {
    if (failSave) throw Exception('yazma hatasi');
    stored = settings;
  }
}
