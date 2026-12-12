import 'package:nordic_dfu/nordic_dfu.dart';

/// Nordic completes the platform call when the transfer succeeds, aborts, or
/// fails. Its event channel is only used for intermediate UI progress.
Future<void> transferScreenFirmware(String deviceId, String filePath,
    void Function(double progress, String message) report) async {
  double progress = 0;
  void stage(String message) => report(progress, message);

  await NordicDfu().startDfu(
    deviceId,
    filePath,
    darwinParameters: const DarwinParameters(
      connectionTimeout: 30,
      alternativeAdvertisingNameEnabled: false,
    ),
    dfuEventHandler: DfuEventHandler(
      onProgressChanged: (address, percent, speed, average, part, parts) {
        progress = percent / 100;
        stage('Updating firmware.... $percent%');
      },
      onDeviceDisconnected: (_) => stage('Device disconnected'),
      onDeviceConnected: (_) => stage('Device connected'),
      onDeviceConnecting: (_) => stage('Connecting to device...'),
      onDeviceDisconnecting: (_) => stage('Disconnecting device'),
      onEnablingDfuMode: (_) => stage('Enabling DFU mode...'),
      onFirmwareValidating: (_) => stage('Validating firmware...'),
      onDfuProcessStarting: (_) => stage('Starting DFU process...'),
      onDfuProcessStarted: (_) => stage('DFU process started...'),
    ),
  );
}
