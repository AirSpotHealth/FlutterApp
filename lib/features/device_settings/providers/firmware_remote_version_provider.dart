import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/core/services/network_service.dart';
import 'package:airspothealth/core/utils/api_endpoints.dart';
import 'package:airspothealth/features/device_settings/models/remote_version.dart';
import 'package:airspothealth/features/device_settings/service/hosted_firmware.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firmware_remote_version_provider.g.dart';

/// Scoped by deviceId and rebuilt when service discovery corrects its model.

@Riverpod(name: 'firmwareRemoteVersionProvider')
class FirmwareRemoteVersionNotifier extends _$FirmwareRemoteVersionNotifier {
  @override
  Future<RemoteVersion?> build(String deviceId) async {
    final model = ref.watch(savedDeviceProvider(deviceId)
        .select((device) => device?.deviceModel ?? DeviceModel.unknown));
    final appVersion = (await PackageInfo.fromPlatform()).version;
    try {
      final result = await NetworkService.instance.get(
        HostedFirmware.checkUrl(ApiEndpoints.versionCheck, model, appVersion),
        {},
      );
      return result.statusCode == 200
          ? HostedFirmware.availableRelease(result.data, model, appVersion)
          : null;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw StateError('Failed to fetch remote version: '
          '${error.response?.statusCode ?? 'Network unavailable'}');
    }
  }

  Future<void> fetchRemoteVersion() async {
    ref.invalidateSelf();
    // Errors are exposed by AsyncValue; button/pull-to-refresh callbacks need not throw.
    try {
      await future;
    } catch (_) {
      // The widget renders the provider's error state.
    }
  }
}
