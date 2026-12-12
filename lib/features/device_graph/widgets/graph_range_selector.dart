import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:airspothealth/features/device_graph/providers/graph_range_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class GraphRangeSelector extends ConsumerWidget {
  const GraphRangeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GraphDataDuration selectedRange = ref.watch(graphDurationProvider);

    return DateRangeSelector(
      selectedRange: selectedRange,
      onRangeSelected: ref.read(graphDurationProvider.notifier).setDuration,
    );
  }
}

class DateRangeSelector extends StatelessWidget {
  final GraphDataDuration selectedRange;
  final ValueChanged<GraphDataDuration> onRangeSelected;

  const DateRangeSelector({
    super.key,
    required this.selectedRange,
    required this.onRangeSelected,
  });

  Future<void> _selectRange(BuildContext context) async {
    final choice = await showModalBottomSheet<_DateChoice>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => _DatePickerSheet(selectedRange: selectedRange));
    if (choice == null || !context.mounted) return;
    final preset = choice.preset;
    if (preset != null) {
      onRangeSelected(GraphDataDuration.forPreset(preset, DateTime.now()));
      return;
    }
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedRange.dateTimeRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
          data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                  primary: AppColors.primaryColorDark,
                  onPrimary: Colors.white,
                  surface: Colors.white,
                  onSurface: AppColors.primaryColorDark)),
          child: child!),
    );
    if (picked != null && context.mounted) {
      onRangeSelected(GraphDataDuration.pickedDays(picked, DateTime.now()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = selectedRange.preset == GraphRangePreset.today
        ? 'Today'
        : selectedRange.formatDates(DateFormat('MMM d'));
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: AppColors.primaryColorDark.withValues(alpha: .2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _selectRange(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.primaryColorDark,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.primaryColorDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_drop_down,
                  size: 18,
                  color: AppColors.primaryColorDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _DateChoice {
  today('Today', GraphRangePreset.today),
  yesterday('Yesterday', GraphRangePreset.yesterday),
  lastSevenDays('Last 7 Days', GraphRangePreset.lastSevenDays),
  custom('Custom Range', null);

  const _DateChoice(this.title, this.preset);
  final String title;
  final GraphRangePreset? preset;
}

class _DatePickerSheet extends StatelessWidget {
  final GraphDataDuration selectedRange;
  const _DatePickerSheet({required this.selectedRange});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final format = DateFormat('MMM d');
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.only(bottom: 16),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'Select Date Range',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColorDark,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
            const Divider(),
            for (final choice in _DateChoice.values)
              _DateOption(
                title: choice.title,
                subtitle: choice.preset == null
                    ? 'Select specific dates'
                    : GraphDataDuration.forPreset(choice.preset!, now)
                        .formatDates(format),
                isSelected: choice.preset == selectedRange.preset,
                onTap: () => Navigator.pop(context, choice),
              ),
          ],
        ),
      ),
    );
  }
}

class _DateOption extends StatelessWidget {
  const _DateOption(
      {required this.title,
      required this.subtitle,
      required this.isSelected,
      required this.onTap});
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColorDark.withValues(alpha: .05)
              : Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.shade200,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    color: isSelected
                        ? AppColors.primaryColorDark
                        : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.primaryColorDark,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
