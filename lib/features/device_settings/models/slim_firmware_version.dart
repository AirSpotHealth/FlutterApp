/// Feature gates use the version reported by the Slim, in major.minor.patch format.
final _deviceVersion = RegExp(r'^(\d+)\.(\d+)\.(\d+)$');

bool slimFirmwareAtLeast(String version, {required int minor, int patch = 0}) {
  final match = _deviceVersion.firstMatch(version);
  if (match == null) return false;
  final major = int.tryParse(match[1]!);
  final reportedMinor = int.tryParse(match[2]!);
  final reportedPatch = int.tryParse(match[3]!);
  if (major == null || reportedMinor == null || reportedPatch == null) {
    return false;
  }
  return major > 0 ||
      reportedMinor > minor ||
      (reportedMinor == minor && reportedPatch >= patch);
}
