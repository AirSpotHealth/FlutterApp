import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/services/map_handoff_service.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/features/device_graph/providers/graph_map_icon_provider.dart';
import 'package:airspothealth/features/device_graph/providers/device_historical_data_provider.dart';
import 'package:airspothealth/features/device_graph/providers/graph_range_provider.dart';
import 'package:airspothealth/features/device_graph/providers/graph_view_mode_provider.dart';
import 'package:airspothealth/features/device_graph/providers/zone_analysis_provider.dart';
import 'package:airspothealth/features/device_graph/widgets/data_graph_widget.dart';
import 'package:airspothealth/features/device_graph/widgets/device_data_transmission_indicator.dart';
import 'package:airspothealth/features/device_graph/widgets/graph_legends.dart';
import 'package:airspothealth/features/device_graph/widgets/graph_range_selector.dart';
import 'package:airspothealth/features/device_graph/widgets/mini_pie_chart_icon.dart';
import 'package:airspothealth/features/device_graph/widgets/zone_pie_chart_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher_string.dart';

class DataGraphWrapper extends ConsumerWidget {
  const DataGraphWrapper({
    super.key,
    required this.deviceId,
  });

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DeviceThresholds thresholds =
        ref.watch(deviceSettingsProvider(deviceId).select((s) => s.thresholds));
    final GraphViewMode viewMode = ref.watch(graphViewModeProvider);

    final Widget mainContent = viewMode == GraphViewMode.graph
        ? _historyChart(ref, thresholds)
        : ZonePieChartWidget(deviceId: deviceId);

    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(padding: const EdgeInsets.only(top: 16), child: mainContent),
        Positioned(
          top: 8,
          left: 16,
          child: Row(
            children: [
              const GraphRangeSelector(),
              const SizedBox(width: 8),
              _buildViewModeToggle(ref, viewMode: viewMode)
            ],
          ),
        ),
        Positioned(
          right: 12,
          child: GraphLegends(
            thresholds: thresholds,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: DeviceDataTransmissionIndicator(deviceId: deviceId),
        ),
      ],
    );
  }

  Widget _historyChart(WidgetRef ref, DeviceThresholds thresholds) {
    final duration = ref.watch(graphDurationProvider);
    final readings = ref.watch(deviceHistoricalDataProvider(
        DeviceHistoryDataRequest(deviceId, duration)));
    return DataGraphWidget(
      thresholds: thresholds,
      deviceDataList: readings.value ?? const [],
      loading: readings.isLoading,
      duration: duration,
      mapIconDataUrl: ref.watch(graphMapIconProvider).value,
      onMapHandoff: _onMapHandoff,
    );
  }

  Widget _buildViewModeToggle(WidgetRef ref,
      {required GraphViewMode viewMode}) {
    return GestureDetector(
      onTap: () {
        ref.read(graphViewModeProvider.notifier).toggleViewMode();
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.neutralWhite,
          borderRadius: BorderRadius.circular(8),
        ),
        child: viewMode == GraphViewMode.graph
            ? MiniPieChartIcon(
                zoneData:
                    ref.watch(zoneAnalysisProvider(deviceId)).aggregatedData,
                size: 26)
            : Image.asset(
                'assets/images/air_graph_icon.png',
                width: 24,
                height: 24,
              ),
      ),
    );
  }

  void _onMapHandoff(int tsMs, int co2) async {
    final service = MapHandoffService();
    try {
      final url = await service.buildSignedMapUrl(
        deviceId: deviceId,
        recordLimit: 500,
        useFragment: true,
        tsMs: tsMs,
        selectedCo2: co2,
      );
      await launchUrlString(url.toString(),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Failed to open map handoff from graph: $e');
    }
  }
}
