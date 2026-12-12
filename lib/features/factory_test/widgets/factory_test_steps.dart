import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/features/factory_test/models/factory_test_models.dart';
import 'package:material_ui/material_ui.dart';

enum FactoryTestStep {
  automatic('Automatic Tests'),
  manual('Manual Tests'),
  submit('Submit Results');

  const FactoryTestStep(this.title);
  final String title;
  bool isEnabled(DeviceFactoryTestState state) => switch (this) {
        automatic => true,
        manual => state.automaticTests.isComplete,
        submit => state.isTestingComplete,
      };
  bool isComplete(DeviceFactoryTestState state) => switch (this) {
        automatic => state.automaticTests.isComplete,
        manual => state.manualTests.isComplete,
        submit => state.isTestingComplete,
      };
  bool isRunning(DeviceFactoryTestState state) => switch (this) {
        automatic =>
          state.phase == DeviceFactoryTestPhase.runningAutomaticTests ||
              state.automaticTests.isRunning,
        manual => state.phase == DeviceFactoryTestPhase.runningManualTests,
        submit => false,
      };
}

class FactoryTestSteps extends StatelessWidget {
  const FactoryTestSteps(
      {required this.state,
      required this.activeIndex,
      required this.onSelected,
      super.key});
  final DeviceFactoryTestState state;
  final int activeIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.backgroundSecondary,
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          for (final step in FactoryTestStep.values) ...[
            if (step.index > 0)
              _buildConnector(FactoryTestStep.values[step.index - 1]),
            Expanded(child: _buildStepperItem(step)),
          ],
        ]),
      );

  Widget _buildConnector(FactoryTestStep step) {
    final isCompleted = step.isComplete(state);
    return Container(
      height: 2,
      width: 20,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color:
            isCompleted ? AppColors.brandColorGreen : AppColors.borderSecondary,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }

  Widget _buildStepperItem(FactoryTestStep step) {
    final index = step.index;
    final isActive = activeIndex == index;
    final isEnabled = step.isEnabled(state);
    final isCompleted = step.isComplete(state);
    final isRunning = step.isRunning(state);

    final _StepAppearance appearance;
    if (isCompleted) {
      appearance = _StepAppearance.complete;
    } else if (isRunning) {
      appearance = _StepAppearance.running;
    } else if (!isEnabled) {
      appearance = _StepAppearance.locked;
    } else {
      appearance =
          isActive ? _StepAppearance.current : _StepAppearance.available;
    }
    final circleColor = appearance.circleColor;
    final textColor = appearance.textColor;
    final backgroundColor = isActive && appearance != _StepAppearance.locked
        ? circleColor.withValues(alpha: 0.1)
        : Colors.transparent;

    final tests = switch (step) {
      FactoryTestStep.automatic => state.automaticTests.tests,
      FactoryTestStep.manual when state.automaticTests.isComplete =>
        state.manualTests.tests,
      _ => const <TestResult>[],
    };
    final finished = tests
        .where((t) =>
            t.status == DeviceTestStatus.pass ||
            t.status == DeviceTestStatus.fail)
        .length;
    return GestureDetector(
      onTap: isEnabled ? () => onSelected(index) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: isActive
              ? Border.all(color: circleColor.withValues(alpha: 0.3), width: 2)
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Circle with number/icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive && !isCompleted && !isRunning
                      ? AppColors.textOnPrimary
                      : circleColor,
                  width: isActive && !isCompleted && !isRunning ? 2 : 1,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: circleColor.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                  child: _StepIndicator(step: step, appearance: appearance)),
            ),
            const SizedBox(height: 8),

            // Title
            Text(
              step.title.replaceAll(' ', '\n'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                fontSize: isActive ? 12 : 11,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            // Optional subtitle for progress
            if (tests.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$finished/${tests.length}',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _StepAppearance {
  complete(AppColors.brandColorGreen, AppColors.brandColorGreen),
  running(AppColors.primaryColor, AppColors.primaryColor),
  current(AppColors.primaryColor, AppColors.primaryColor),
  available(AppColors.backgroundPrimary, AppColors.textPrimary),
  locked(AppColors.backgroundTertiary, AppColors.textDisabled);

  const _StepAppearance(this.circleColor, this.textColor);
  final Color circleColor;
  final Color textColor;
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.appearance});
  final FactoryTestStep step;
  final _StepAppearance appearance;

  @override
  Widget build(BuildContext context) {
    if (appearance == _StepAppearance.complete) {
      return const Icon(Icons.check, color: AppColors.textOnPrimary, size: 16);
    }
    if (appearance == _StepAppearance.running) {
      return const SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(
              strokeWidth: 2, color: AppColors.textOnPrimary));
    }
    final numberColor = switch (appearance) {
      _StepAppearance.available => AppColors.textSecondary,
      _StepAppearance.locked => AppColors.textDisabled,
      _ => AppColors.textOnPrimary,
    };
    return Text('${step.index + 1}',
        style: TextStyle(
          color: numberColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ));
  }
}
