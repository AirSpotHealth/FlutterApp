import 'package:airspothealth/core/providers/auto_sync_preference_provider.dart';
import 'package:airspothealth/core/providers/auto_sync_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/cloud_sync_cards.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/features/device_settings/providers/sensor_configuration_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CloudSyncControls extends ConsumerWidget {
  const CloudSyncControls(
      {super.key, required this.deviceId, required this.userEmail});
  final String deviceId;
  final String userEmail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serial = ref.watch(sensorConfigurationProvider(deviceId)
        .select((config) => config.valueOrNull?.serialNumber));
    final sync = serial == null
        ? const DeviceSyncState()
        : ref.watch(deviceSyncStateProvider(serial));
    final busy = sync.status == SyncStatus.syncing;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CloudSyncStatusCard(syncState: sync),
        const SizedBox(height: 12),
        const _AutoSyncToggleCard(),
        const SizedBox(height: 12),
        CloudSyncDeviceCard(
            deviceId: deviceId, serialNumber: serial, userEmail: userEmail),
        const SizedBox(height: 24),
        _SyncNowButton(
            isSyncing: busy,
            onPressed: busy || serial == null
                ? null
                : () => ref
                    .read(autoSyncProvider.notifier)
                    .syncNow(serialNumber: serial, bleDeviceId: deviceId)),
        if (sync.status == SyncStatus.error && sync.errorMessage != null) ...[
          const SizedBox(height: 12),
          _ErrorBanner(message: sync.errorMessage!),
        ],
      ]),
    );
  }
}

class _AutoSyncToggleCard extends ConsumerWidget {
  const _AutoSyncToggleCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CloudSyncCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.sync,
              color: AppColors.primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Auto-Sync',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Sync data automatically when connected',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: ref.watch(autoSyncPreferenceProvider),
            onChanged: ref.read(autoSyncPreferenceProvider.notifier).setEnabled,
            activeTrackColor: AppColors.primaryColor,
          ),
        ],
      ),
    );
  }
}

class _SyncNowButton extends StatelessWidget {
  const _SyncNowButton({
    required this.isSyncing,
    required this.onPressed,
  });

  final bool isSyncing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: isSyncing
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.cloud_upload_outlined, size: 18),
        label: Text(isSyncing ? 'Syncing...' : 'Sync Now'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.neutralGreyLight,
          disabledForegroundColor: AppColors.neutralGrey,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.brandColorRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.brandColorRed.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: 18,
            color: AppColors.brandColorRed,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.brandColorRed,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
