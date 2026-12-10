import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/features/factory_test/models/factory_test_models.dart';
import 'package:airspothealth/features/factory_test/widgets/device_tab_item.dart';
import 'package:material_ui/material_ui.dart';

class DeviceTabsBar extends StatelessWidget {
  const DeviceTabsBar({
    super.key,
    required this.devices,
    required this.onTabItemTap,
    required this.onAddDevice,
    required this.onRemoveDevice,
    required this.onShowDeviceOptions,
    required this.currentTab,
  });

  final List<FactoryTestDevice> devices;
  final Function(int index) onTabItemTap;
  final VoidCallback onAddDevice;
  final Function(String deviceId) onRemoveDevice;
  final Function(FactoryTestDevice device) onShowDeviceOptions;
  final int currentTab;

  @override
  Widget build(BuildContext context) {
    if (devices.isEmpty) return const SizedBox();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundPrimary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              // Tabs with ListenableBuilder to listen to tab changes
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    final isActive = currentTab == index;

                    return ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 120,
                        minWidth: 80,
                      ),
                      child: DeviceTabItem(
                        device: device,
                        isActive: isActive,
                        onTap: () => onTabItemTap(index),
                        onClose: () {
                          // if it is complete or in queue don't show the dialog just remove it
                          if (device.isCompleted || device.isQueued) {
                            onRemoveDevice(device.deviceId);
                            return;
                          }
                          onShowDeviceOptions(device);
                        },
                      ),
                    );
                  },
                ),
              ),
              // Add button
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  onPressed: onAddDevice,
                  icon: Icon(
                    Icons.add,
                    color: AppColors.textSecondary,
                  ),
                  tooltip: 'Add Device',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
