import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_plus/isar_plus.dart';

class SettingsTestTransport extends BleDeviceCommunicationNotifier {
  SettingsTestTransport(this.write);

  final Future<bool> Function(List<int>) write;
  @override
  int? build(String arg) => null;
  @override
  Future<bool> sendCommand(List<int> command) => write(command);
}

class SettingsTestStorage extends Fake implements IsarService {
  SettingsTestStorage(this.db);
  final Isar db;
  bool failWrite = false;
  @override
  IsarCollection<String, DeviceSettings> get deviceSettings =>
      db.deviceSettings;
  @override
  T read<T>(T Function(Isar) query) => db.read(query);
  @override
  void write(void Function(Isar) update) {
    if (failWrite) throw StateError('Storage unavailable');
    db.write(update);
  }
}
