import 'package:airspothealth/features/device_settings/widgets/sensor_preparing_notice.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/features/device_settings/providers/sensor_error_provider.dart';
import 'package:airspothealth/features/report_issue/providers/issue_reporting_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Compact inline widget for showing sensor error in device list
class SensorErrorBanner extends ConsumerWidget {
  const SensorErrorBanner({
    required this.deviceId,
    this.firmware,
    super.key,
  });

  final String deviceId;
  final String? firmware;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sensorError = ref.watch(sensorErrorProvider(deviceId));

    if (sensorError == null) {
      return const SizedBox.shrink();
    }
    if (sensorError.isPreparing) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: SensorPreparingNotice(),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.red.shade600,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                sensorError.isSlim
                    ? '${sensorError.errorMessage}. Try Refresh or Reset Sensor, or report the issue.'
                    : 'Sensor issue detected. Try restarting or report the issue.',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _reportIssue(context, ref),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.shade600,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Report',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _reportIssue(BuildContext context, WidgetRef ref) {
    final sensorError = ref.read(sensorErrorProvider(deviceId));
    if (sensorError == null) return;

    ref.read(issueReportingProvider.notifier).prefillFromSensorError(
          deviceId: deviceId,
          firmware: firmware,
          errorCode: sensorError.errorCode,
          recoveryAttempts: sensorError.recoveryAttempts,
          errorMessage: sensorError.errorMessage,
        );

    context.pushNamed(RouteNames.reportIssue);
  }
}
