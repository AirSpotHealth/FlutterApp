import '../../features/device_settings/models/asc_data.dart';
import '../../features/device_settings/models/device_sensor_config_data.dart';
import '../../features/device_settings/models/device_variant.dart';
import '../models/battery_state.dart';
import 'history_reply.dart';

class DeviceReplyDecoder {
  const DeviceReplyDecoder({required this.slim, required this.legacyScreen});
  final bool slim;
  final bool legacyScreen;

  /// Frame: `FF AA 20 01 [battery%] [qi] [nPM status] CKSUM`. The nPM status
  /// byte (bit7 valid, bit0 charging, bit1 fault) exists from Slim 0.22.11;
  /// older firmware sends a 7-byte frame without it.
  BatteryState parseBatteryLevel(List<int> data) =>
      BatteryState(data[4] <= 100 ? data[4] : null, data[5] == 0x01,
          chargeStatus: SlimChargeStatus.fromFrame(data));

  /// Frame: `FF AA 46 03 [battery%] [qi] [nPM status] CKSUM` (length 02 and no
  /// status byte before 0.22.11). Marks the battery state as low-battery
  /// lockout so the UI shows a charging-wait state.
  BatteryState parseLowBatteryLockout(List<int> data) => BatteryState(
        data.length > 4 && data[4] <= 100 ? data[4] : null,
        data.length > 5 && data[5] == 0x01,
        lowBatteryLockout: true,
        chargeStatus: SlimChargeStatus.fromFrame(data),
      );

  String parseText(List<int> data) =>
      String.fromCharCodes(data, 4, 4 + data[3]);
  HistoryReply? parseGetCo2History(List<int> data) => HistoryReply.decode(data,
      slim: slim,
      legacyScreen: legacyScreen,
      localOffset: DateTime.now().timeZoneOffset);

  bool isCalibrationFailure(List<int> data) =>
      slim && data.length == 6 && data[3] == 1 && data[4] == 0xff;

  int? parseCalibrateSensors(List<int> data) {
    // Check if this is a calibration done message (byte[3] == 0x01)
    if (data.length >= 8 && data[3] == 0x01) {
      // Parse correction value from bytes 4-5
      int frc = (data[4] << 8) | data[5];

      // Check sign in byte 6 (0x00 = positive, 0x01 = negative)
      if (data[6] == 0x01) {
        frc = -frc;
      }

      return frc;
    }
    // The start acknowledgement has no correction yet.
    return null;
  }

  int parseRecalibrationTime(List<int> data) => (data[4] << 8) | data[5];

  int? parseRecalibrationConfirm(List<int> data) {
    if (data.length < 8) return null;

    // combine the 5th and 6th bytes to get the recalibration time
    int frc = (data[4] << 8) | data[5];

    // if the 7th byte is 0x00 then it is negative value else positive
    if (data[6] == 0x01) {
      frc = -frc;
    }

    return frc;
  }

  AscData parseAscData(List<int> data) {
    if (slim) {
      if (data.length != 8) {
        throw const FormatException('Invalid Slim calibration correction');
      }
      final correction = (data[4] << 8) | data[5];
      return AscData(correction: data[6] == 1 ? -correction : correction);
    }
    final count = (data[4] << 8) | data[5];
    int correction = (data[6] << 8) | data[7];
    if (data[8] == 0x01) {
      correction = -correction;
    }
    return AscData(
      count: count,
      correction: correction,
    );
  }

  String parseMemoryDump(List<int> data) {
    final dumpData = data.sublist(4, data.length - 1);
    final dumpString = dumpData.map((e) => e.toRadixString(16)).join();
    return dumpString;
  }

  int parseOneByte(List<int> data, int index) => data[index];

  DeviceSensorConfigData parseSensorDetails(List<int> data) {
    if (data.length < 21) {
      // Basic check for minimum length
      throw Exception(
          'Invalid data length for SensorDetails. Expected at least 21 bytes, got ${data.length}');
    }

    int offset = 4; // Start of payload after ffaa3010

    var rawTempOffset = (data[offset++] << 8) | data[offset++];
    // Convert this to actual temperature using the formula:
    // T_offset [°C] = word[0] * (175 / (2^16 - 1))
    // word[0] is rawTempOffset (a 16-bit integer)
    // (2^16 - 1) is 65535
    final double actualTempOffset = rawTempOffset * (175.0 / 65535.0);

    final altitude = (data[offset++] << 8) | data[offset++];
    final ambientPressureMbar = (data[offset++] << 8) | data[offset++];
    final ascEnabled = data[offset++] == 0x01;
    final ascTarget = (data[offset++] << 8) | data[offset++];

    final serialNoBytes = data.sublist(offset, offset + 6);
    offset += 6;
    final serialNumber = serialNoBytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();

    final sensorVariantByte = data[offset++];
    final sensorVariant = DeviceVariant.fromValue(sensorVariantByte).name;

    // Note: Checksum is at data[offset] or data[data.length-1]
    // We are not verifying checksum here but it's good practice to do so.

    return DeviceSensorConfigData(
      temperatureOffset: actualTempOffset, // Use the converted double value
      sensorAltitude: altitude,
      ambientPressure: ambientPressureMbar,
      ascEnabled: ascEnabled,
      ascTarget: ascTarget,
      serialNumber: serialNumber,
      sensorVariant: sensorVariant,
    );
  }
}

enum ResponseCommand {
  co2Value(0x01),
  setAlarmResult(0x02),
  setVibrationResult(0x03),
  setTimeResult(0x04),
  setPowerMode(0x05),
  disconnectResult(0x06),
  setCoo2Ppm(0x07),
  initialData(0x08),
  getAlias(0x09),
  setAliasResult(0x0A),
  getCo2History(0x0C),
  calibrateSensors(0x0D),
  setContinuosDisplayResult(0x0E),
  setCalibrationMode(0x11),
  firmwareVersion(0x13),
  recalibrationTime(0x0F),
  recalibrationConfirm(0x1F),
  locateMyAirspot(0x10),
  dataEraseDone(0xFD),
  batteryLevel(0x20),
  lowBatteryLockout(0x46),
  dndMode(0x22),
  populateFakeData(0x23),
  resetSensorResult(0x24),
  ascData(0x25),
  getMemoryDump(0x26),
  ascDayCount(0x2A),
  getDeviceVariant(0x2B),
  getAdvancedAlarmSettings(0x2F),
  getSensorDetails(0x30);

  const ResponseCommand(this.value);
  final int value;

  static ResponseCommand? tryFromValue(int value) {
    for (final command in values) {
      if (command.value == value) return command;
    }
    return null;
  }

  factory ResponseCommand.fromValue(int value) =>
      ResponseCommand.values.firstWhere((e) => e.value == value,
          orElse: () => throw 'Invalid value: $value');
}
