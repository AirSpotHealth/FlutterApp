import 'package:airspothealth/core/theme/app_theme.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/widgets/settings_switch_tile.dart';
import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_item_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_switch_row.dart';
import 'package:airspothealth/features/home/models/menu_item.dart';
import 'package:airspothealth/features/home/widgets/menu_item_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpSettings(WidgetTester tester, List<Widget> rows,
    {double scale = 1}) async {
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.theme.copyWith(visualDensity: VisualDensity.standard),
    home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: SizedBox(
          // 375 logical pixels on iPhone SE, less the page's side padding.
          width: 375 - 32,
          child: ListView(children: rows),
        ),
      ),
    ),
  ));
}

void main() {
  testWidgets('device links, switches and switches with Advanced align',
      (tester) async {
    final changes = <bool>[];
    var advancedTaps = 0;
    await pumpSettings(tester, [
      SettingItemWidget(
          item: SettingItem(
              title: 'Calibration',
              assetIcon: Assets.device,
              route: 'calibrate')),
      SettingSwitchRow(
          title: 'Auto Connect',
          asset: Assets.device,
          value: true,
          onChanged: changes.add),
      SettingSwitchRow(
          title: 'Alarm',
          asset: Assets.device,
          value: false,
          onChanged: changes.add,
          linkLabel: 'Advanced',
          onLinkPressed: () => advancedTaps++),
    ]);
    final height = tester.getSize(find.byType(SettingItemWidget).first).height;
    for (final row in find.byType(SettingSwitchRow).evaluate()) {
      expect(row.size!.height, height);
    }
    expect(tester.getSize(find.byType(Switch).last).height,
        greaterThanOrEqualTo(kMinInteractiveDimension));
    await tester.tap(find.text('Advanced'));
    expect(advancedTaps, 1);
    expect(changes, isEmpty);
    await tester.tap(find.byType(Switch).last);
    expect(changes, [true]);
    expect(advancedTaps, 1);
  });

  testWidgets('app preference rows match navigation and grow for larger text',
      (tester) async {
    final changes = <bool>[];
    final rows = [
      const MenuItemWidget(
        menuItem: MenuItem(title: 'Report an Issue', iconAsset: Assets.device),
        dense: true,
      ),
      SettingsSwitchTile(
          title: 'Blog Posts',
          subtitle: 'New articles',
          icon: Icons.newspaper,
          value: false,
          onChanged: changes.add),
    ];
    await pumpSettings(tester, rows);
    final height = tester.getSize(find.byType(MenuItemWidget)).height;
    expect(tester.getSize(find.byType(SettingsSwitchTile)).height, height);
    await tester.tap(find.text('Blog Posts'));
    expect(changes, [true]);

    await pumpSettings(tester, rows, scale: 2);
    final tile = tester.getRect(find.byType(SettingsSwitchTile));
    expect(tile.height, greaterThan(height));
    expect(
        tile.contains(tester.getBottomLeft(find.text('New articles'))), isTrue);
    expect(tester.takeException(), isNull);
  });
}
