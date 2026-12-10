import '../models/device_data_type.dart';
import 'live_reading.dart';

typedef HistorySample = ({DateTime at, DeviceDataType type, int value});

sealed class HistoryReply {
  const HistoryReply();

  static HistoryReply? decode(
    List<int> frame, {
    required bool slim,
    required bool legacyScreen,
    required Duration localOffset,
  }) {
    if (frame.length < 5 ||
        frame[0] != 0xff ||
        frame[1] != 0xaa ||
        frame[2] != 0x0c) {
      return null;
    }
    final size = frame[3];
    final pointer = size == 1 && frame.length == 7;
    if (slim) {
      final checksum =
          frame.take(frame.length - 1).fold(0, (sum, byte) => sum + byte) &
              0xff;
      if (frame.last != checksum ||
          !(pointer ||
              (size > 0 && size % 8 == 0 && size == frame.length - 7))) {
        return null;
      }
    }
    int word(int i) => frame[i] << 8 | frame[i + 1];
    if (pointer) return HistoryPointer(word(4));
    if (frame.length == 6 && size == 1 && frame.last == 0xb8) {
      return const HistoryComplete();
    }
    DateTime timestamp(int i) =>
        LiveReading.decodeDeviceTime(word(i) << 16 | word(i + 2), localOffset);
    if (legacyScreen) {
      if (size < 6 || frame.length < size + 5) return null;
      var at = timestamp(4);
      final count = size - 5;
      if (count == 1) {
        return LegacyHistory(
            [(at: at, type: DeviceDataType.co2, value: frame[9])]);
      }
      if (count.isOdd) return null;
      final step = Duration(
          seconds: switch (frame[8]) { 0 => 180, 1 => 60, 2 => 5, _ => 0 });
      final readings = <DateTime, int>{};
      for (var i = 9; i < 9 + count; i += 2) {
        at = at.add(step);
        readings.putIfAbsent(at, () => word(i));
      }
      return LegacyHistory([
        for (final entry in readings.entries)
          (at: entry.key, type: DeviceDataType.co2, value: entry.value)
      ]);
    }

    if (size == 0) return const HistoryPage([], null);
    if (frame.length < 15 || (frame.length - 7) % 8 != 0) return null;
    final samples = <HistorySample>[];
    for (var i = 4; i < frame.length - 3; i += 8) {
      final type = DeviceDataType.fromByte(frame[i + 6]);
      final raw = slim ? frame[i + 5] << 8 | frame[i + 4] : word(i + 4);
      final value = switch (type) {
        DeviceDataType.calibrationCorrection ||
        DeviceDataType.calibrationCorrectionOld ||
        DeviceDataType.calibrationAdjustment ||
        DeviceDataType.rawCo2 ||
        DeviceDataType.sampleCorrection ||
        DeviceDataType.sampleTemperature =>
          raw.toSigned(16),
        _ => raw,
      };
      samples.add((at: timestamp(i), type: type, value: value));
    }
    return HistoryPage(samples, word(frame.length - 3));
  }
}

final class HistoryPointer extends HistoryReply {
  const HistoryPointer(this.page);
  final int page;
}

final class HistoryPage extends HistoryReply {
  const HistoryPage(this.samples, this.page);
  final List<HistorySample> samples;
  final int? page;
}

final class LegacyHistory extends HistoryReply {
  const LegacyHistory(this.samples);
  final List<HistorySample> samples;
}

final class HistoryComplete extends HistoryReply {
  const HistoryComplete();
}
