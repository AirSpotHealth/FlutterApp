import 'package:airspothealth/core/widgets/custom_bottom_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (initial, expected) in [(350, 400), (460, 450), (601, 600)]) {
    testWidgets('numeric picker maps stored $initial to $expected',
        (tester) async {
      int? selected;
      await tester.pumpWidget(MaterialApp(
          home: Builder(
              builder: (context) => Scaffold(
                  body: TextButton(
                      onPressed: () => CustomBottomPicker.showNumeric(
                          context: context,
                          min: 400,
                          max: 600,
                          step: 50,
                          initialValue: initial,
                          onSubmit: (value) => selected = value),
                      child: const Text('Pick'))))));
      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(selected, expected);
    });
  }
}
