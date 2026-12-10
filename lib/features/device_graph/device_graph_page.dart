import 'providers/graph_range_provider.dart';
import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/app_logo.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:airspothealth/features/device_graph/widgets/data_graph_wrapper.dart';
import 'package:airspothealth/features/device_graph/widgets/device_current_value_widget.dart';
import 'package:airspothealth/features/device_graph/widgets/device_data_aggregate_card.dart';
import 'package:airspothealth/features/device_graph/widgets/graph_settings_widget.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:airspothealth/features/device_settings/providers/device_data_download_provider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class DeviceGraphPage extends ConsumerStatefulWidget {
  const DeviceGraphPage({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<DeviceGraphPage> createState() => _DeviceGraphPageState();
}

class _DeviceGraphPageState extends ConsumerState<DeviceGraphPage> {
  String get deviceId => widget.deviceId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(graphDurationProvider.notifier).validateDateTimeRange();
      ref.listenManual(graphDurationProvider, (previous, next) {
        ref
            .read(deviceHistoryDataRequestProvider(deviceId).notifier)
            .requestForRange(next);
      }, fireImmediately: true);
    });
  }

  @override
  void didUpdateWidget(DeviceGraphPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.deviceId != deviceId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
              .read(deviceHistoryDataRequestProvider(deviceId).notifier)
              .requestForRange(ref.read(graphDurationProvider));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final BleDevice device = ref.read(bleDeviceProvider(deviceId));
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: const AppLogo(width: 100),
        actions: [
          ExportDataButton(deviceId: deviceId),
          GraphSettingsWidget(),
          SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom: true,
        child: isLandscape
            ? _buildLandscapeLayout(context, device)
            : _buildPortraitLayout(context, device),
      ),
    );
  }

  Widget _buildPortraitLayout(BuildContext context, BleDevice device) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.center,
          child: Text(
            device.alias ?? device.name,
            style: context.textTheme.bodyMedium?.weight600,
          ),
        ),
        const SizedBox(height: 12),
        DeviceCurrentValueWidget(deviceId: device.deviceId),
        const SizedBox(height: 12),
        DeviceDataAggregateCard(deviceId: device.deviceId),
        const SizedBox(height: 12),
        Flexible(child: DataGraphWrapper(deviceId: device.deviceId)),
      ],
    );
  }

  Widget _buildLandscapeLayout(BuildContext context, BleDevice device) {
    return Column(
      children: [
        // Device name at top
        const SizedBox(height: 8),
        Text(
          device.alias ?? device.name,
          style: context.textTheme.bodyMedium?.weight600,
        ),
        const SizedBox(height: 8),
        // Main content in row layout
        Expanded(
          child: Row(
            children: [
              // Left side: Stats panel
              SizedBox(
                width: 320, // Fixed width for stats
                child: SingleChildScrollView(
                    child: Column(
                  children: [
                    DeviceCurrentValueWidget(deviceId: device.deviceId),
                    const SizedBox(height: 12),
                    DeviceDataAggregateCard(deviceId: device.deviceId),
                  ],
                )),
              ),
              const SizedBox(width: 16),
              // Right side: Graph
              Expanded(
                child: DataGraphWrapper(deviceId: device.deviceId),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ExportDataButton extends ConsumerWidget {
  const ExportDataButton({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncProgressValue progress =
        ref.watch(deviceDataDownloadProvider(deviceId));

    final deviceDataRequest =
        ref.watch(deviceHistoryDataRequestProvider(deviceId));

    final isDownloading =
        deviceDataRequest is AsyncInProgress || progress is AsyncInProgress;

    return PopupMenuButton(
      icon: switch (progress) {
        AsyncSuccess() => Icon(
            Icons.download_done,
            color: Colors.white,
          ),
        AsyncInProgress() => CupertinoActivityIndicator(),
        AsyncFailure() => FaIcon(FontAwesomeIcons.fileCsv),
        _ => FaIcon(FontAwesomeIcons.fileCsv),
      },
      enabled: !isDownloading,
      offset: const Offset(0, 48),
      itemBuilder: (context) {
        return [
          PopupMenuItem(
            onTap: () {
              ref
                  .read(deviceDataDownloadProvider(deviceId).notifier)
                  .downloadDeviceData(share: false);
            },
            child: Row(
              children: [
                FaIcon(FontAwesomeIcons.fileCsv, color: Colors.green),
                const SizedBox(width: 8),
                const Text('Save as CSV'),
              ],
            ),
          ),
          PopupMenuItem(
            onTap: () {
              ref
                  .read(deviceDataDownloadProvider(deviceId).notifier)
                  .downloadDeviceData(share: true);
            },
            child: Row(
              children: [
                FaIcon(FontAwesomeIcons.share, color: Colors.blue),
                const SizedBox(width: 8),
                const Text('Share'),
              ],
            ),
          ),
        ];
      },
    );
  }
}
