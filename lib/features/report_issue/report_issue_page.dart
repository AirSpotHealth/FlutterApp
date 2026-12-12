import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/button.dart';
import 'package:airspothealth/features/report_issue/models/issue_report.dart';
import 'package:airspothealth/features/report_issue/providers/issue_reporting_provider.dart';
import 'package:airspothealth/features/report_issue/widgets/attachment_picker.dart';
import 'package:airspothealth/features/report_issue/widgets/description_field.dart';
import 'package:airspothealth/features/report_issue/widgets/device_selector.dart';
import 'package:airspothealth/features/report_issue/widgets/email_field.dart';
import 'package:airspothealth/features/report_issue/widgets/info_banner.dart';
import 'package:airspothealth/features/report_issue/widgets/issue_type_selector.dart';
import 'package:airspothealth/features/report_issue/widgets/section_title.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ReportIssuePage extends ConsumerStatefulWidget {
  const ReportIssuePage({super.key});

  @override
  ConsumerState<ReportIssuePage> createState() => _ReportIssuePageState();
}

class _ReportIssuePageState extends ConsumerState<ReportIssuePage> {
  final _descriptionController = TextEditingController();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final draft = ref.read(issueReportingProvider);
    _descriptionController.text = draft.description;
    _emailController.text = draft.contactEmail ?? '';
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(issueReportingProvider.select((draft) => (
          issueType: draft.issueType,
          selectedDeviceId: draft.selectedDeviceId,
          attachmentPath: draft.attachmentPath,
          status: draft.status,
        )));
    final actions = ref.read(issueReportingProvider.notifier);

    // Listen for success/error states
    ref.listen<IssueReportingState>(issueReportingProvider, (previous, next) {
      if (next.status == IssueSubmissionStatus.success) {
        context.showSnackBar('Issue reported successfully!');
        context.pop();
      } else if (next.status == IssueSubmissionStatus.error &&
          next.errorMessage != null) {
        context.showSnackBar(next.errorMessage!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Report an Issue'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const InfoBanner(
              message:
                  'Help us improve! Report any issues you encounter with the app or your AirSpot device.',
            ),
            const SizedBox(height: 24),

            // Issue Type
            const SectionTitle('Issue Type *'),
            const SizedBox(height: 8),
            IssueTypeSelector(
              value: state.issueType,
              onChanged: (value) {
                if (value != null) {
                  actions.setIssueType(value);
                }
              },
            ),
            const SizedBox(height: 16),

            // Device Selector (only shown for device issues)
            if (state.issueType == IssueType.device) ...[
              const SectionTitle('Select Device'),
              const SizedBox(height: 8),
              DeviceSelector(
                devices: ref.watch(bleSavedDevicesProvider),
                selectedDeviceId: state.selectedDeviceId,
                onChanged: (BleDevice? device) {
                  actions.setSelectedDevice(
                    device?.deviceId,
                    device?.firmwareVersion,
                  );
                },
              ),
              const SizedBox(height: 16),
            ],

            // Description
            const SectionTitle('Description *'),
            const SizedBox(height: 8),
            DescriptionField(
              controller: _descriptionController,
              onChanged: actions.setDescription,
            ),
            const SizedBox(height: 16),

            // Contact Email
            const SectionTitle('Email for Follow-up (Optional)'),
            const SizedBox(height: 8),
            EmailField(
              controller: _emailController,
              onChanged: actions.setContactEmail,
            ),
            const SizedBox(height: 16),

            // Attachment
            const SectionTitle('Attachment (Optional)'),
            const SizedBox(height: 8),
            AttachmentPicker(
              attachmentPath: state.attachmentPath,
              onPickAttachment: _pickAttachment,
              onRemoveAttachment: () {
                actions.setAttachment(null);
              },
            ),
            const SizedBox(height: 32),

            // Submit Button
            Button(
              label: 'Submit Issue',
              loading: state.status == IssueSubmissionStatus.submitting,
              onPressed: state.status == IssueSubmissionStatus.submitting
                  ? null
                  : () {
                      if (_formKey.currentState?.validate() ?? false) {
                        final deviceId = state.selectedDeviceId;
                        if (deviceId != null &&
                            !ref
                                .read(bleSavedDevicesProvider)
                                .any((d) => d.deviceId == deviceId)) {
                          actions.setSelectedDevice(null, null);
                        }
                        actions.submitIssue();
                      }
                    },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAttachment() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (mounted && result != null && result.files.isNotEmpty) {
        final path = result.files.first.path;
        if (path != null) {
          ref.read(issueReportingProvider.notifier).setAttachment(path);
        }
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
      if (mounted) {
        context.showSnackBar('Failed to pick image');
      }
    }
  }
}
