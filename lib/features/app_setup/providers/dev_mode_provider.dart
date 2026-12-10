import 'package:airspothealth/core/services/prefs_service.dart';
import 'package:airspothealth/core/utils/storage_keys.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dev_mode_provider.g.dart';

@Riverpod(name: 'devModeProvider', keepAlive: true)
class DevModeNotifier extends _$DevModeNotifier {
  final PrefsService _prefsService = PrefsService();

  @override
  bool build() {
    return _prefsService.getBool(StorageKeys.devMode);
  }

  void enableDevMode() {
    _prefsService.setBool(StorageKeys.devMode, true);
    state = true;
  }

  void disableDevMode() {
    _prefsService.setBool(StorageKeys.devMode, false);
    state = false;
  }

  void toggleDevMode() {
    state = !state;

    if (state) {
      _prefsService.setBool(StorageKeys.devMode, true);
    } else {
      _prefsService.setBool(StorageKeys.devMode, false);
    }
  }
}
