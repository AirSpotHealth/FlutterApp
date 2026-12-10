import 'dart:convert';
import 'dart:io';

import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/services/device_repository.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:airspothealth/features/device_graph/providers/graph_range_provider.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:airspothealth/features/device_settings/service/reading_csv.dart';
import 'package:file_saver/file_saver.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'device_data_download_provider.g.dart';

@Riverpod(name: 'deviceDataDownloadProvider')
class DeviceDataDownloadNotifier extends _$DeviceDataDownloadNotifier {
  String get deviceId => arg;

  static final _dateFormat = DateFormat('yyyy-MM-dd-HH-mm-ss');

  @override
  AsyncProgressValue<bool> build(String arg) => const AsyncNone();

  Future<void> downloadDeviceData(
      {bool share = false, bool last7Days = false}) async {
    if (state is AsyncInProgress) return;
    final now = DateTime.now();
    final range = last7Days
        ? GraphDataDuration.custom(DateTimeRange(
            start: now.subtract(const Duration(days: 7)).startOfDay, end: now))
        : ref.read(graphDurationProvider);

    state = const AsyncInProgress(0.5, message: 'Downloading device data....');
    try {
      ref.read(graphDurationProvider.notifier).setDuration(range);
      final result = await ref
          .read(deviceHistoryDataRequestProvider(deviceId).notifier)
          .requestForRange(range);
      if (!ref.mounted) return;
      if (result is AsyncFailure<void>) {
        state = AsyncFailure(result.error);
        return;
      }
      state = const AsyncInProgress(0.5, message: 'Processing device data....');
      final dates = range.dateTimeRange;
      final deviceDatas = ref
          .read(deviceRepositoryProvider(deviceId))
          .exportReadings(
              dates.start, dates.end.isToday ? DateTime.now() : dates.end);
      if (deviceDatas.isEmpty) {
        state = AsyncFailure('No data found for the device');
        return;
      }

      final device = ref.read(bleDeviceProvider(deviceId));
      final csvContent = generateReadingCsv(deviceDatas);
      final alias = device.alias;
      final deviceName =
          alias == null || alias == 'Airspot' ? device.name : alias;
      final fileName = _generateFileName(deviceDatas, deviceName);

      final deviceVersion = device.firmwareVersion;

      final csvHeader =
          "DEVICE NAME: $deviceName\nDEVICE VERSION: $deviceVersion\n\n";

      await _saveCsvFile(csvHeader + csvContent,
          fileName: fileName, share: share);

      if (ref.mounted) state = const AsyncSuccess(true);
    } catch (e) {
      debugPrint('Failed to download device data: $e');
      if (ref.mounted) state = AsyncFailure(e.toString());
    }
  }

  String _generateFileName(List<DeviceData> deviceDatas, String deviceName) {
    final DateTime firstDateTime = deviceDatas
        .firstWhere(
          (data) => data.dateTime.isAfter(DateTime(2020)),
          orElse: () => deviceDatas.first,
        )
        .dateTime;
    final DateTime lastDateTime = deviceDatas
        .lastWhere(
          (data) => data.dateTime.isAfter(DateTime(2020)),
          orElse: () => deviceDatas.last,
        )
        .dateTime;
    final dateRange =
        '${_dateFormat.format(firstDateTime)} - ${_dateFormat.format(lastDateTime)}';

    return '$deviceName-$dateRange';
  }

  Future<void> _saveCsvFile(String csvContent,
      {required String fileName, required bool share}) async {
    final directory = await getApplicationDocumentsDirectory();
    if (!ref.mounted) return;
    final File file =
        File('${directory.path}/$fileName${Platform.isIOS ? '.csv' : ''}');

    state = AsyncInProgress(0.8, message: 'Generating CSV file....');

    final bytes = utf8.encode(csvContent);
    await file.writeAsBytes(bytes);

    if (!ref.mounted) return;
    state = const AsyncInProgress(1.0,
        message: 'Device data ready for download....');

    if (share) {
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)],
        text: fileName,
        // For iOS: provide a share origin rect (center of screen)
        sharePositionOrigin:
            Platform.isIOS ? const Rect.fromLTWH(0, 0, 100, 100) : null,
      ));
    } else {
      await FileSaver.instance.saveAs(
          name: fileName,
          bytes: bytes,
          mimeType: MimeType.csv,
          fileExtension: 'csv');
    }
  }
}
