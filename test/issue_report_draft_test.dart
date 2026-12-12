import 'package:airspothealth/features/report_issue/models/issue_report.dart';
import 'package:airspothealth/features/report_issue/providers/issue_reporting_provider.dart';
import 'package:airspothealth/features/report_issue/report_issue_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('erasing a prefilled contact email clears the report draft',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final draft = container.read(issueReportingProvider.notifier);
    draft.setIssueType(IssueType.app);
    draft.setDescription('App report details');
    draft.setContactEmail('reporter@example.org');
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ReportIssuePage())));
    final email = find.widgetWithText(TextFormField, 'reporter@example.org');
    await tester.ensureVisible(email);
    await tester.enterText(email, '');
    expect(container.read(issueReportingProvider).contactEmail, isNull);
    expect(container.read(issueReportingProvider).description,
        'App report details');
  });
  test(
      'switching devices or issue type cannot carry old firmware into a report',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final draft = container.read(issueReportingProvider.notifier);
    draft.setSelectedDevice('slim', '0.22.9');
    draft.setSelectedDevice('screen', null);
    expect(
        container.read(issueReportingProvider).selectedDeviceFirmware, isNull);
    draft.setIssueType(IssueType.app);
    expect(container.read(issueReportingProvider).selectedDeviceId, isNull);
  });
}
