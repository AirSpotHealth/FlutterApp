/// Decoded NUS CO₂ notification. Both device models use the same three layouts.
sealed class LiveReading {
  const LiveReading(this.at);
  final DateTime at;

  static LiveReading decode(List<int> bytes, DateTime receivedAt) {
    if (bytes.length < 6) throw const FormatException('Incomplete CO₂ reading');
    int word(int offset) => (bytes[offset] << 8) | bytes[offset + 1];
    final timestamped = bytes.length >= 10;
    final value = word(timestamped ? 8 : 4);
    if (value == 0xffff) {
      return SensorFault(receivedAt, timestamped ? bytes[4] : 0,
          bytes.length >= 11 ? bytes[5] : 0);
    }

    final at = timestamped
        ? decodeDeviceTime((word(4) << 16) | word(6), receivedAt.timeZoneOffset)
        : receivedAt;
    final extended = bytes.length >= 15 && bytes[3] == 0x0a;
    return Co2Sample(at, value,
        temperature: extended ? word(10).toSigned(16) / 100 : null,
        humidity: extended ? word(12) / 100 : null);
  }

  static DateTime decodeDeviceTime(int seconds, Duration localOffset) =>
      DateTime.fromMillisecondsSinceEpoch(
          (seconds - localOffset.inSeconds) * 1000);
}

final class Co2Sample extends LiveReading {
  const Co2Sample(super.at, this.ppm, {this.temperature, this.humidity});
  final int ppm;
  final double? temperature;
  final double? humidity;
}

final class SensorFault extends LiveReading {
  const SensorFault(super.at, this.code, this.recoveryAttempts);
  final int code;
  final int recoveryAttempts;
}
