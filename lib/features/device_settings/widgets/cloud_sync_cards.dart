import 'package:airspothealth/core/providers/auto_sync_provider.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class CloudSyncCard extends StatelessWidget {
  const CloudSyncCard(
      {super.key,
      required this.child,
      this.border,
      this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final BoxBorder? border;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: border,
          boxShadow: [
            BoxShadow(
                color: AppColors.shadowPrimary,
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: child,
      );
}

class CloudSyncStatusCard extends StatelessWidget {
  const CloudSyncStatusCard({
    super.key,
    required this.syncState,
  });

  final DeviceSyncState syncState;

  @override
  Widget build(BuildContext context) {
    final (icon, color, title, subtitle) = _presentation();
    return CloudSyncCard(
      padding: const EdgeInsets.all(20),
      border: Border.all(color: color.withValues(alpha: 0.3)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: syncState.status == SyncStatus.syncing
                ? SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: color,
                    ),
                  )
                : Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (IconData, Color, String, String) _presentation() {
    final lastSyncTime = syncState.lastSyncTime;
    return switch (syncState.status) {
      SyncStatus.syncing => (
          Icons.cloud_sync_outlined,
          AppColors.primaryColor,
          'Syncing...',
          'Uploading data to the cloud',
        ),
      SyncStatus.success => (
          Icons.cloud_done_outlined,
          AppColors.brandColorGreen,
          'Synced',
          lastSyncTime != null
              ? 'Last synced ${_formatTime(lastSyncTime)}'
              : 'All data is up to date',
        ),
      SyncStatus.error => (
          Icons.cloud_off_outlined,
          AppColors.brandColorRed,
          'Sync Failed',
          'Tap Sync Now to retry',
        ),
      SyncStatus.idle => (
          Icons.cloud_outlined,
          AppColors.neutralGrey,
          'Not yet synced',
          'Data will sync automatically',
        ),
    };
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM d, h:mm a').format(dateTime);
  }
}

class CloudSyncDeviceCard extends ConsumerWidget {
  const CloudSyncDeviceCard({
    super.key,
    required this.deviceId,
    required this.serialNumber,
    required this.userEmail,
  });

  final String deviceId;
  final String? serialNumber;
  final String userEmail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(savedDeviceProvider(deviceId).select((device) {
      return device?.alias?.isNotEmpty == true ? device?.alias : device?.name;
    }));
    return CloudSyncCard(
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.memory,
            label: 'Device',
            value: name ?? serialNumber ?? 'Loading...',
          ),
          Divider(color: AppColors.neutralGreyLight, height: 20),
          _InfoRow(
            icon: Icons.person_outline,
            label: 'Account',
            value: userEmail,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textTertiary),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
