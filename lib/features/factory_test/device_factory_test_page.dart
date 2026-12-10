import 'widgets/factory_connection_status.dart';
import 'widgets/factory_queue_view.dart';
import 'widgets/factory_test_header.dart';
import 'widgets/factory_test_steps.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/factory_test/models/factory_test_models.dart';
import 'package:airspothealth/features/factory_test/providers/factory_test_devices_provider.dart';
import 'package:airspothealth/features/factory_test/providers/factory_test_provider.dart';
import 'package:airspothealth/features/factory_test/widgets/automatic_tests_tab.dart';
import 'package:airspothealth/features/factory_test/widgets/manual_tests_tab.dart';
import 'package:airspothealth/features/factory_test/widgets/submit_results_tab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceFactoryTestPage extends ConsumerStatefulWidget {
  const DeviceFactoryTestPage({
    super.key,
    required this.deviceId,
    this.showHeader = true,
  });

  final String deviceId;
  final bool showHeader;

  @override
  ConsumerState<DeviceFactoryTestPage> createState() => _FactoryTestPageState();
}

class _FactoryTestPageState extends ConsumerState<DeviceFactoryTestPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: FactoryTestStep.values.length, vsync: this);
    _pageController = PageController();
  }

  @override
  void dispose() {
    // Clean up controllers
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  /// Check if any tests are currently in progress
  bool _isTestInProgress(DeviceFactoryTestState state) {
    // Check if automatic tests are running
    if (state.automaticTests.isRunning) return true;

    // Check if in connecting/factory mode setup phases
    if (state.phase == DeviceFactoryTestPhase.connecting ||
        state.phase == DeviceFactoryTestPhase.enteringFactoryMode ||
        state.phase == DeviceFactoryTestPhase.reconnecting ||
        state.phase == DeviceFactoryTestPhase.runningAutomaticTests ||
        state.phase == DeviceFactoryTestPhase.runningManualTests) {
      return true;
    }

    // Check if any manual tests have been started (not in notStarted state)
    if (state.manualTests.tests.any((test) =>
        test.status == DeviceTestStatus.running ||
        test.status == DeviceTestStatus.pass ||
        test.status == DeviceTestStatus.fail)) {
      return true;
    }

    return false;
  }

  /// Handle back navigation with confirmation if tests are in progress
  Future<bool> _handleBackNavigation() async {
    final factoryTestState = ref.read(factoryTestProvider(widget.deviceId));

    if (_isTestInProgress(factoryTestState)) {
      return await _showExitConfirmationDialog() ?? false;
    }

    return true; // Allow navigation if no tests in progress
  }

  Future<void> _leavePage() async {
    final navigator = Navigator.of(context);
    if (await _handleBackNavigation() && mounted) navigator.pop();
  }

  /// Show confirmation dialog when trying to exit during tests
  Future<bool?> _showExitConfirmationDialog() async {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: AppColors.backgroundPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 400,
            maxHeight: 500,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.warning_rounded,
                      color: AppColors.brandColorRed,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Exit Factory Test?',
                        style: context.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Tests are currently in progress. If you exit now:\n\n'
                  '• All test data will be lost\n'
                  '• The device will restart in normal mode\n'
                  '• You will need to start the factory test process again\n\n'
                  'Are you sure you want to continue?',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(
                        'Stay',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        Navigator.of(context).pop(true);
                        // Send 0xDE command to end factory test mode and restart device in normal mode
                        final notifier = ref.read(
                            factoryTestProvider(widget.deviceId).notifier);
                        await notifier.endFactoryTestMode();
                        notifier.dispose();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandColorRed,
                        foregroundColor: AppColors.textOnPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Exit & Restart Device',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final devicesState = ref.watch(factoryTestDevicesProvider);

    // Find this device in the queue
    final deviceInQueue = devicesState.devices.firstWhereOrNull(
      (device) => device.deviceId == widget.deviceId,
    );

    if (deviceInQueue == null) {
      return Center(
        child: Text(
          'Device not found in queue',
          style: context.textTheme.bodyMedium?.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      );
    }

    // If device is still queued, show queue position screen
    if (deviceInQueue.queueStatus == DeviceQueueStatus.queued) {
      return FactoryQueueView(
          device: deviceInQueue, showHeader: widget.showHeader);
    }

    ref.listen<DeviceFactoryTestState>(
      factoryTestProvider(widget.deviceId),
      (previous, current) {
        if (mounted) {
          _updateTabBasedOnProgress(current);
        }
      },
    );

    final factoryTestState = ref.watch(factoryTestProvider(widget.deviceId));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leavePage();
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundSecondary,
        body: Column(
          children: [
            if (widget.showHeader)
              ListenableBuilder(
                listenable: _tabController,
                builder: (context, _) {
                  final step = FactoryTestStep.values[_tabController.index];
                  final variant = factoryTestState.selectedDeviceVariant;
                  return FactoryTestHeader(
                    deviceName: factoryTestState.selectedDevice.name,
                    badge: 'Step ${step.index + 1}: ${step.title}',
                    sensorInfo: variant == null
                        ? null
                        : 'Sensor: ${variant == 0 ? 'SCD40' : 'SCD41'}',
                    onBack: _leavePage,
                  );
                },
              ),
            FactoryConnectionStatus(
                phase: factoryTestState.phase, error: factoryTestState.error),
            ListenableBuilder(
                listenable: _tabController,
                builder: (context, _) => FactoryTestSteps(
                    state: factoryTestState,
                    activeIndex: _tabController.index,
                    onSelected: (index) =>
                        _onTabTapped(index, factoryTestState))),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  if (FactoryTestStep.values[index]
                      .isEnabled(factoryTestState)) {
                    _tabController.animateTo(index);
                  } else {
                    // Don't allow swiping to disabled pages
                    _pageController.animateToPage(
                      _tabController.index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                    _showTabRestrictedMessage(index);
                  }
                },
                children: [
                  AutomaticTestsTab(deviceId: widget.deviceId),
                  ManualTestsTab(deviceId: widget.deviceId),
                  SubmitResultsTab(deviceId: widget.deviceId),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateTabBasedOnProgress(DeviceFactoryTestState state) {
    if (!mounted) return;

    final currentIndex = _tabController.index;
    int newIndex = currentIndex;

    debugPrint(
        '[${widget.deviceId}] _updateTabBasedOnProgress called with phase: ${state.phase}');
    debugPrint('[${widget.deviceId}] Current tab index: $currentIndex');
    debugPrint(
        '[${widget.deviceId}] Auto tests complete: ${state.automaticTests.isComplete}');
    debugPrint(
        '[${widget.deviceId}] Manual tests complete: ${state.manualTests.isComplete}');
    debugPrint(
        '[${widget.deviceId}] All testing complete: ${state.isTestingComplete}');

    // Check if all tests are complete and should move to submit tab
    if (state.isTestingComplete && currentIndex < 2) {
      newIndex = 2;
    } else {
      // Otherwise, use phase-based logic
      switch (state.phase) {
        case DeviceFactoryTestPhase.connecting:
        case DeviceFactoryTestPhase.enteringFactoryMode:
        case DeviceFactoryTestPhase.reconnecting:
        case DeviceFactoryTestPhase.runningAutomaticTests:
          // Only move to auto tests if we're not already on a later tab
          if (currentIndex == 0 ||
              (!state.automaticTests.isComplete && currentIndex > 0)) {
            newIndex = 0;
          }
          break;
        case DeviceFactoryTestPhase.runningManualTests:
          // Only switch to manual tests if automatic tests are complete and we're not on submit tab
          if (state.automaticTests.isComplete && currentIndex < 2) {
            newIndex = 1;
          }
          break;
        case DeviceFactoryTestPhase.completed:
          newIndex = 2;
          break;
        case DeviceFactoryTestPhase.error:
          // Don't auto-change for error states
          break;
      }
    }

    debugPrint('[${widget.deviceId}] Calculated new tab index: $newIndex');

    // Only change tabs if necessary and if the tab is enabled
    if (newIndex != currentIndex &&
        FactoryTestStep.values[newIndex].isEnabled(state) &&
        mounted) {
      debugPrint('[${widget.deviceId}] Switching to tab $newIndex');
      _tabController.animateTo(newIndex);
      _pageController.animateToPage(
        newIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      debugPrint(
          '[${widget.deviceId}] No tab switch needed - current: $currentIndex, calculated: $newIndex, enabled: ${FactoryTestStep.values[newIndex].isEnabled(state)}');
    }
  }

  void _onTabTapped(int index, DeviceFactoryTestState state) {
    if (!FactoryTestStep.values[index].isEnabled(state)) {
      _showTabRestrictedMessage(index);
      return;
    }

    _tabController.animateTo(index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _showTabRestrictedMessage(int index) {
    String message;
    switch (index) {
      case 0:
        message = 'Automatic tests are ready to run';
        break;
      case 1:
        message = 'Complete automatic tests first';
        break;
      case 2:
        message = 'Complete all tests first';
        break;
      default:
        message = 'Step not available yet';
    }

    context.showSnackBar(message);
  }
}
