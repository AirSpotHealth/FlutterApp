import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:airspothealth/features/device_graph/models/zone_analysis_data.dart';
import 'package:airspothealth/features/device_graph/widgets/graph_range_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final first = DateTime(2026, 10, 3);
  final last = DateTime(2026, 10, 5);
  DeviceData reading(DateTime day, int ppm,
          {DeviceDataType type = DeviceDataType.co2}) =>
      DeviceData(
          deviceId: 'zones', dateTime: day, value: ppm, type: type.index);

  test(
      'zone totals come from raw readings and include midnight and both threshold boundaries',
      () {
    final rows = [
      reading(last, 1000),
      for (int i = 0; i < 201; i++)
        reading(first.add(Duration(seconds: i)), i < 200 ? 750 : 800),
      reading(first, 900, type: DeviceDataType.sampleHumidity),
      reading(last, 850),
    ];
    var visits = 0;
    final zones = ZoneAnalysisResult.fromReadings(rows.map((r) {
      visits++;
      return r;
    }), const DeviceThresholds());
    expect(visits, rows.length);
    expect(zones.dailyData.map((day) => day.date), [last, first]);
    expect(zones.dailyData.first.zoneData.dominantZone, 'yellow');
    final totals = zones.aggregatedData;
    expect((
      totals.totalDataPoints,
      totals.greenPercentage,
      totals.yellowPercentage,
      totals.redPercentage
    ), (
      203,
      99,
      1,
      0
    ));
    expect(
        ZoneAnalysisResult.fromReadings([], const DeviceThresholds()).hasData,
        false);
  });

  test(
      'rolling presets use calendar days and custom ranges retain their identity',
      () {
    final now = DateTime(2026, 10, 5, 0, 15);
    final week =
        GraphDataDuration.forPreset(GraphRangePreset.lastSevenDays, now);
    expect(week.dateTimeRange.start, DateTime(2026, 9, 28));
    expect(
        GraphDataDuration.forPreset(GraphRangePreset.yesterday, now)
            .dateTimeRange
            .start,
        DateTime(2026, 10, 4));
    expect(week, isNot(GraphDataDuration.custom(week.dateTimeRange)));
    expect(
        GraphDataDuration.pickedDays(DateTimeRange(start: first, end: now), now)
            .dateTimeRange
            .end,
        now);
    expect(
        GraphDataDuration.pickedDays(
                DateTimeRange(start: first, end: first), now)
            .dateTimeRange
            .end,
        DateTime(2026, 10, 3, 23, 59, 59));
  });

  testWidgets(
      'custom date picker cancellation and confirmation leave the graph route in place',
      (tester) async {
    final selections = <GraphDataDuration>[];
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => Scaffold(
                body: TextButton(
                    child: const Text('Open graph'),
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => Scaffold(
                              body: DateRangeSelector(
                                  selectedRange: GraphDataDuration.today,
                                  onRangeSelected: selections.add))));
                    })))));
    await tester.tap(find.text('Open graph'));
    await tester.pumpAndSettle();
    Future<void> openCustom() async {
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom Range'));
      await tester.pumpAndSettle();
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
    }

    await openCustom();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(selections, isEmpty);
    await openCustom();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(selections.single.preset, isNull);
    expect(find.byType(DateRangeSelector), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
