import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/app_setup/providers/patch_update_provider.dart';
import 'package:airspothealth/features/app_setup/widgets/patch_update_dialog.dart';
import 'package:airspothealth/core/providers/app_notification_preferences_provider.dart';
import 'package:airspothealth/core/providers/bluetooth_state_provider.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/widgets/app_logo.dart';
import 'package:airspothealth/features/add_device/providers/ble_search_results_provider.dart';
import 'package:airspothealth/features/app_setup/providers/app_version_provider.dart';
import 'package:airspothealth/features/home/widgets/app_update_banner.dart';
import 'package:airspothealth/features/home/widgets/menu_item_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();

    // Initialize app notification preferences to sync topic subscriptions
    // This ensures users receive FCM notifications even if they don't visit the App Setup page
    ref.read(appNotificationPreferencesProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final show = await ref.read(patchUpdateProvider.notifier).checkOnLaunch();
      if (mounted && show && ModalRoute.of(context)?.isCurrent == true) {
        await showPatchUpdateDialog(context);
      }
    });
    _checkAppVersion();
    _scanForDevices();
  }

  void _checkAppVersion() {
    // Check for app updates
    ref.read(appVersionProvider);
  }

  void _scanForDevices() {
    // if bluetooth is on, start scanning for devices
    if (ref.read(bluetoothStateProvider) == BluetoothAdapterState.on) {
      ref.read(bluetoothSearchResultsProvider.notifier).startScan();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: AppLogo(testEnabled: ref.watch(devModeProvider)),
        ),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemCount: MenuItems.items.length,
        itemBuilder: (context, index) {
          final menuItem = MenuItems.items[index];

          // Check if this is the App Setup menu item
          if (menuItem.route == RouteNames.appSetup) {
            return AppUpdateBanner(
              menuItem: menuItem,
            );
          }

          return MenuItemWidget(menuItem: menuItem);
        },
      ),
    );
  }
}
