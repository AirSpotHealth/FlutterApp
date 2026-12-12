import 'dart:typed_data';

typedef AlarmSetting = ({int threshold, int repeat, bool enabled});

/// The Screen and Slim share the leading settings fields. Later firmware
/// appends optional fields ahead of the checksum.
final class InitialSettingsReply {
  InitialSettingsReply(List<int> frame)
      : _bytes = Uint8List.fromList(frame.sublist(4, frame.length - 1)) {
    if (_bytes.length < 9) {
      throw const FormatException('Incomplete initial settings');
    }
  }

  final Uint8List _bytes;
  int _byte(int i, [int fallback = 0]) =>
      i < _bytes.length ? _bytes[i] : fallback;
  int _word(int i, int fallback) =>
      i + 1 < _bytes.length ? _bytes[i] << 8 | _bytes[i + 1] : fallback;

  bool get alarm => _byte(0) == 1;
  bool get vibration => _byte(1) == 1;
  int get powerMode => _byte(2);
  int get greenLimit => _word(3, 0);
  int get yellowLimit => _word(5, 0);
  bool get continuousScreen => _byte(7) == 1;
  bool get autoCalibration => _byte(8) == 1;
  bool get dnd => _byte(9) == 1;
  DateTime get dndStart => DateTime(0, 0, 0, _byte(10), _byte(11));
  DateTime get dndEnd => DateTime(0, 0, 0, _byte(12), _byte(13));
  int get calibrationTarget => _word(14, 426);
  int get uiMode => _byte(16);
  int get graphMax => _word(17, 1600);
  int get graphMin => _word(19, 0);
  bool get screenOnAlarm => _bytes.length < 63 || _byte(21) == 1;
  bool get alarmOnFall => _bytes.length >= 63 && _byte(22) == 1;
  List<AlarmSetting>? get alarms => _bytes.length < 63
      ? null
      : [
          for (var i = 23; i < 63; i += 4)
            (
              threshold: _word(i, 0),
              repeat: _byte(i + 2),
              enabled: _byte(i + 3) == 1
            ),
        ];
  double? get scaling =>
      _bytes.length < 67 ? null : ByteData.sublistView(_bytes).getFloat32(63);
  bool get flightMode => _byte(67) == 1;
}
