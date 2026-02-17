import 'package:flutter/material.dart';
import '../../../theme/theme.dart';

class DateRangeButton extends StatelessWidget {
  final DateTimeRange? dateRange;
  final VoidCallback onTap;

  const DateRangeButton({
    super.key,
    required this.dateRange,
    required this.onTap,
  });

  String _formatDateRange() {
    if (dateRange == null) {
      return 'Seleccionar Rango';
    }

    final months = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic'
    ];

    final startDay = dateRange!.start.day;
    final startMonth = months[dateRange!.start.month - 1];
    final endDay = dateRange!.end.day;
    final endMonth = months[dateRange!.end.month - 1];

    return '$startDay $startMonth - $endDay $endMonth';
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: theme.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.primary.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today, color: theme.primary, size: 18),
            const SizedBox(width: 10),
            Text(
              _formatDateRange(),
              style: TextStyle(
                color: theme.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.keyboard_arrow_down, color: theme.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
