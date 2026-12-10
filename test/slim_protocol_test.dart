import 'package:airspothealth/core/protocol/initial_settings_reply.dart';
import 'package:airspothealth/core/protocol/device_reply_decoder.dart';
import 'package:airspothealth/core/protocol/live_reading.dart';
import 'package:airspothealth/core/protocol/history_reply.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:airspothealth/features/device_settings/models/slim_settling_state.dart';
import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/models/device_capabilities.dart';
import 'package:airspothealth/core/services/ble_data_service.dart';
import 'package:airspothealth/core/services/ble_device_communicator.dart';
import 'package:airspothealth/features/device_settings/providers/device_variant_provider.dart';
import 'package:airspothealth/features/device_settings/service/slim_update_verification.dart';
import 'package:airspothealth/features/devices/providers/device_battery_level_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'slim_test_helpers.dart';

void main() {
  test(
      'settling response and unknown extensions do not crash the shared parser',
      () {
    const hex = 'ffaa3c1601000000000000000000000000000000000000000000fc';
    final settling = [
      for (var i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16)
    ];
    expect(SlimSettlingState.fromFrame(settling).stage, 0);
    final device = BleDevice(
        deviceId: 'test',
        name: 'Slim',
        address: 'test',
        platform: 'test',
        firmwareVersion: '0.22.1',
        deviceModelValue: DeviceModel.airspotSlim.index);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    for (final response in [
      settling,
      frame(0x3d, [0, 0]),
      frame(0x7e, [0])
    ]) {
      final parsed = Provider<dynamic>(
          (ref) => BleDataService.parseResponseCommand(ref, device, response));
      expect(container.read(parsed), isNull);
    }
    expect(ResponseCommand.tryFromValue(0x01), ResponseCommand.co2Value);
    expect(ResponseCommand.tryFromValue(0x20), ResponseCommand.batteryLevel);
  });
  DeviceReplyDecoder parser(DeviceModel model) => DeviceReplyDecoder(
      slim: model == DeviceModel.airspotSlim, legacyScreen: false);
  final slim = parser(DeviceModel.airspotSlim);
  test('recorded Screen and Slim live readings retain their wire semantics',
      () {
    // Screen offset-probe (13 Oct) and Slim comparison (22 Oct 2026).
    final screen = LiveReading.decode(
        [0xff, 0xaa, 0x01, 0x02, 0x6a, 0xce, 0xae, 0x35, 0x02, 0x2f, 0xf8],
        DateTime.now()) as Co2Sample;
    expect(screen.ppm, 559);

    expect(screen.temperature, isNull);
    final slim = LiveReading.decode([
      0xff,
      0xaa,
      0x01,
      0x0a,
      0x6a,
      0xd9,
      0xf5,
      0xb9,
      0x01,
      0xc2,
      0x09,
      0xf1,
      0x15,
      0x8d,
      0x04
    ], DateTime.now()) as Co2Sample;
    expect(slim.ppm, 450);
    expect(slim.temperature, 25.45);
    expect(slim.humidity, 55.17);
  });

  test('legacy Screen history preserves the device clock and sample interval',
      () {
    final packet = frame(0x0c, [0x6a, 0xce, 0xae, 0x35, 2, 2, 47, 2, 51]);
    final decoded = HistoryReply.decode(packet,
        slim: false,
        legacyScreen: true,
        localOffset: Duration.zero) as LegacyHistory;
    expect(decoded.samples.map((s) => s.value), [559, 563]);
    expect(decoded.samples.map((s) => s.at.millisecondsSinceEpoch ~/ 1000),
        [0x6aceae35 + 5, 0x6aceae35 + 10]);
    expect(
        HistoryReply.decode(packet.sublist(0, 9),
            slim: false, legacyScreen: true, localOffset: Duration.zero),
        isNull);
  });

  test(
      'short initial settings leave optional fields at their firmware defaults',
      () {
    final reply =
        InitialSettingsReply(frame(0x08, [1, 0, 2, 3, 32, 4, 176, 1, 1]));
    expect((reply.greenLimit, reply.yellowLimit), (800, 1200));
    expect((reply.powerMode, reply.dnd, reply.alarms, reply.scaling),
        (2, false, null, null));
    expect((reply.calibrationTarget, reply.graphMax, reply.screenOnAlarm),
        (426, 1600, true));
  });

  test('Slim excludes Screen-only controls', () {
    final slimCaps = DeviceCapabilities.fromModel(DeviceModel.airspotSlim);
    expect(slimCaps.hasScreen(), isFalse);
    expect(slimCaps.hasAlarm(), isFalse);
    expect(slimCaps.hasVibration(), isFalse);
    expect(slimCaps.supportsDnd(), isFalse);
    expect(slimCaps.supportsManualFlightMode(), isFalse);
    expect(slimCaps.supportsScreenSettings(), isFalse);
    expect(slimCaps.supportsSlimLedStatus(), isTrue);
    expect(slimCaps.supportsLocate(), isTrue);
    expect(
        DeviceCapabilities.fromModel(DeviceModel.airspotScreen)
            .supportsManualFlightMode(),
        isTrue);
  });
  test('extended live reading and legacy battery response', () {
    final reading = LiveReading.decode(
        frame(1, [0, 0, 0, 1, 3, 32, 0xff, 0x9c, 0x13, 0x88]),
        DateTime.now()) as Co2Sample;
    expect(reading.ppm, 800);
    expect(reading.temperature, -1);
    expect(reading.humidity, 50);
    final battery = slim.parseBatteryLevel(frame(0x20, [85, 1], length: 1));
    expect(battery.level, 85);
    expect(battery.isCharging, true);
  });
  test(
      'charging notifications need an observed model-specific power transition',
      () {
    final screen = parser(DeviceModel.airspotScreen);
    final off = screen.parseBatteryLevel(frame(0x20, [70, 0], length: 1));
    final on = screen.parseBatteryLevel(frame(0x20, [70, 1], length: 1));
    const missing = BatteryState(null, false);
    expect(on.startedChargingAfter(off, DeviceModel.airspotScreen), isTrue);
    expect(on.startedChargingAfter(on, DeviceModel.airspotScreen), isFalse);
    expect(
        on.startedChargingAfter(missing, DeviceModel.airspotScreen), isFalse);
    expect(on.startedChargingAfter(off, DeviceModel.airspotSlim), isFalse);
    BatteryState status(int flags) =>
        slim.parseBatteryLevel(frame(0x20, [70, 1, flags], length: 1));
    final idle = status(0x80), charging = status(0x81), fault = status(0x82);
    expect(
        charging.startedChargingAfter(idle, DeviceModel.airspotSlim), isTrue);
    expect(charging.startedChargingAfter(charging, DeviceModel.airspotSlim),
        isFalse);
    expect(fault.startedChargingAfter(idle, DeviceModel.airspotSlim), isFalse);
    expect(charging.startedChargingAfter(missing, DeviceModel.airspotSlim),
        isFalse);
  });
  test('nPM charger status byte distinguishes the four charging states', () {
    SlimChargeStatus? status(int qi, int flags) => slim
        .parseBatteryLevel(frame(0x20, [60, qi, flags], length: 1))
        .chargeStatus;
    expect(status(0, 0x80), SlimChargeStatus.offCharger);
    expect(status(1, 0x81), SlimChargeStatus.charging);
    expect(status(1, 0x80), SlimChargeStatus.onChargerNotCharging);
    expect(status(1, 0x82), SlimChargeStatus.fault);
    expect(status(1, 0x83), SlimChargeStatus.fault);
    // Valid bit clear, or older 7-byte frame: unknown, fall back to Qi only.
    expect(status(1, 0x01), isNull);
    final legacy = slim.parseBatteryLevel(frame(0x20, [60, 1], length: 1));
    expect(legacy.chargeStatus, isNull);
    expect(legacy.batteryCharging, isTrue);
    final onPadIdle =
        slim.parseBatteryLevel(frame(0x20, [60, 1, 0x80], length: 1));
    expect(onPadIdle.isCharging, isTrue);
    expect(onPadIdle.batteryCharging, isFalse);
    expect(
        slim
            .parseLowBatteryLockout(frame(0x46, [1, 1, 0x81], length: 3))
            .chargeStatus,
        SlimChargeStatus.charging);
  });
  test(
      'battery events include removal and unavailable ADC without losing pad state',
      () {
    expect(slim.parseBatteryLevel(frame(0x20, [60, 1], length: 1)).isCharging,
        true);
    expect(slim.parseBatteryLevel(frame(0x20, [60, 0], length: 1)).isCharging,
        false);
    final unavailable =
        slim.parseBatteryLevel(frame(0x20, [255, 1], length: 1));
    expect(unavailable.level, isNull);
    expect(unavailable.isCharging, true);
    expect(slim.parseLowBatteryLockout(frame(0x46, [255, 0])).level, isNull);
    final error = LiveReading.decode(
            frame(1, [0x43, 0, 0, 0, 255, 255, 0, 0, 0, 0]), DateTime.now())
        as SensorFault;
    expect(error.recoveryAttempts, 0);
    expect(error.code, 0x43);
  });
  test('Slim history uses little endian, Screen retains existing decoding', () {
    final page = frame(0x0c, [0, 0, 0, 1, 0x20, 3, 0, 0, 0, 1], length: 8);
    expect((slim.parseGetCo2History(page) as HistoryPage).samples.single.value,
        800);
    expect(
        (parser(DeviceModel.airspotScreen).parseGetCo2History(page)
                as HistoryPage)
            .samples
            .single
            .value,
        8195);
    expect(
        (slim.parseGetCo2History(frame(0x0c, [1, 2], length: 1))
                as HistoryPointer)
            .page,
        258);
  });
  test('diagnostic IDs and signed corrections preserve recovery payloads', () {
    for (final model in [DeviceModel.airspotSlim, DeviceModel.airspotScreen]) {
      final decoder = parser(model);
      for (final item in [
        [0x15, 5, DeviceDataType.sdkError.index, 5],
        [0x16, 42, DeviceDataType.faultReset.index, 42],
        [0x06, 65162, DeviceDataType.calibrationCorrection.index, -374],
        [0x0d, 32768, DeviceDataType.calibrationCorrectionOld.index, -32768],
        [0x0a, 60000, DeviceDataType.timeSync.index, 60000],
        [0x00, 40000, DeviceDataType.co2.index, 40000],
        [0x18, 65516, DeviceDataType.rawCo2.index, -20],
        [0x19, 65162, DeviceDataType.sampleCorrection.index, -374],
        [0x1a, 65286, DeviceDataType.sampleTemperature.index, -250],
        [0x1d, 72, DeviceDataType.sampleBatteryPercent.index, 72],
        [0x20, 32768, DeviceDataType.sampleStatus.index, 32768],
        [0xff, 65535, DeviceDataType.empty.index, 65535],
      ]) {
        final bytes = model == DeviceModel.airspotSlim
            ? [item[1] & 255, item[1] >> 8]
            : [item[1] >> 8, item[1] & 255];
        final record = (decoder.parseGetCo2History(frame(
                    0x0c, [0, 0, 0, 1, ...bytes, item[0], 0, 0, 1], length: 8))
                as HistoryPage)
            .samples
            .single;
        expect(record.type.index, item[2]);
        expect(record.value, item[3]);
      }
    }
  });
  test('malformed Slim history cannot masquerade as a completed download', () {
    final valid = frame(0x0c, [0, 0, 0, 1, 0x20, 3, 0, 0, 0, 1], length: 8);
    final badChecksum = List<int>.from(valid)..last ^= 1;
    expect(slim.parseGetCo2History(badChecksum), isNull);
    expect(slim.parseGetCo2History(valid.sublist(0, 10)), isNull);
    expect(slim.parseGetCo2History(frame(0x0c, [], length: 0)), isNull);
    expect(
        slim.parseGetCo2History(
            frame(0x0c, valid.sublist(4, valid.length - 1), length: 16)),
        isNull);
    expect(slim.parseGetCo2History(frame(0x0c, [1], length: 1)), isNull);
  });
  test('Slim calibration correction and sensor identity', () {
    expect(
        slim.parseAscData(frame(0x25, [0, 42, 1], length: 1)).correction, -42);
    expect(
        parser(DeviceModel.airspotScreen)
            .parseAscData(frame(0x25, [0, 3, 0, 42, 0]))
            .count,
        3);
    final details = slim.parseSensorDetails(frame(
        0x30, [0, 0, 0, 0, 3, 0xf5, 0, 1, 0x90, 83, 76, 73, 77, 48, 49, 2]));
    expect(details.sensorVariant, 'STCC4');
    expect(DeviceVariant.fromValue(2), DeviceVariant.stcc4);
    expect(slim.parseCalibrateSensors(frame(0x0d, [0, 42, 1], length: 1)), -42);
    expect(slim.parseRecalibrationTime(frame(0x0f, [0, 60], length: 1)), 60);
  });
  test('calibration failure is distinct from signed correction and Screen', () {
    expect(slim.isCalibrationFailure(frame(0x0d, [0xff])), true);
    expect(
        slim.isCalibrationFailure(frame(0x0d, [0xff, 0, 1], length: 1)), false);
    expect(
        parser(DeviceModel.airspotScreen)
            .isCalibrationFailure(frame(0x0d, [0xff])),
        false);
    expect(ResponseCommand.fromValue(0x11), ResponseCommand.setCalibrationMode);
  });
  test('post-update success requires valid fresh version and live frames', () {
    final check = SlimUpdateVerification('0.14.6');
    check.accept(frame(0x13, '0.14.5'.codeUnits));
    check.accept(frame(1, [0, 0, 0, 1, 3, 32, 0, 0, 0, 0]));
    expect(check.complete, false);
    check.accept(frame(0x13, '0.14.6'.codeUnits)..last = 0);
    expect(check.complete, false);
    check.accept(frame(0x13, '0.14.6'.codeUnits));
    expect(check.complete, true);
    check.accept(frame(1, [0, 0, 0, 0, 255, 255, 0, 0, 0, 0]));
    expect(check.complete, false);
  });
  test('suspended communicator rejects app commands and restores ownership',
      () async {
    final communicator = BleDeviceCommunicator(deviceId: 'test');
    await communicator.suspend();
    expect(await communicator.initialize(), false);
    expect(await communicator.sendCommand([1]), false);
    communicator.resume();
    expect(communicator.isSuspended, false);
    communicator.dispose();
  });
  test('DFU routing preserves Slim identity and trusts discovered SMP', () {
    expect(DeviceModel.forDfu(DeviceModel.airspotSlim, hasSmpService: false),
        DeviceModel.airspotSlim);
    expect(DeviceModel.forDfu(DeviceModel.airspotScreen, hasSmpService: true),
        DeviceModel.airspotSlim);
    expect(
        DeviceModel.forDfu(null, hasSmpService: true), DeviceModel.airspotSlim);
    expect(DeviceModel.forDfu(DeviceModel.airspotScreen, hasSmpService: false),
        DeviceModel.airspotScreen);
    expect(DeviceModel.forDfu(null, hasSmpService: false),
        DeviceModel.airspotScreen);
  });
  test('Slim local OTA enabled while Screen capabilities stay intact', () {
    expect(
        DeviceCapabilities.fromModel(DeviceModel.airspotSlim)
            .supportsDeviceUpdate(),
        true);
    expect(
        DeviceCapabilities.fromModel(DeviceModel.airspotScreen)
            .supportsDeviceUpdate(),
        true);
    expect(DeviceCapabilities.fromModel(DeviceModel.airspotSlim).hasScreen(),
        false);
  });
}
