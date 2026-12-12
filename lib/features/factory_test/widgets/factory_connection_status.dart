import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/factory_test/models/factory_test_models.dart';
import 'package:material_ui/material_ui.dart';

class FactoryConnectionStatus extends StatelessWidget {
  const FactoryConnectionStatus({required this.phase, this.error, super.key});
  final DeviceFactoryTestPhase phase;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final statusText = switch (phase) {
      DeviceFactoryTestPhase.connecting => 'Connecting to device...',
      DeviceFactoryTestPhase.enteringFactoryMode => 'Entering factory mode...',
      DeviceFactoryTestPhase.reconnecting =>
        'Device restarting, waiting for reconnection...',
      DeviceFactoryTestPhase.error => error ?? 'Unknown error occurred',
      DeviceFactoryTestPhase.runningAutomaticTests ||
      DeviceFactoryTestPhase.runningManualTests ||
      DeviceFactoryTestPhase.completed =>
        null,
    };
    if (statusText == null) return const SizedBox.shrink();
    final isError = phase == DeviceFactoryTestPhase.error;
    final statusColor =
        isError ? AppColors.brandColorRed : AppColors.primaryColor;
    return SizedBox(
      height: 56,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: statusColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            if (!isError) ...[
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: statusColor,
                ),
              ),
            ] else ...[
              Icon(
                Icons.error,
                color: statusColor,
                size: 16,
              ),
            ],
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                statusText,
                style: context.textTheme.bodySmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isError) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.warning,
                color: statusColor,
                size: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
