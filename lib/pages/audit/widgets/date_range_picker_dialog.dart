import 'package:flutter/material.dart';
import '../../../theme/theme.dart';

class DateRangePickerDialog extends StatefulWidget {
  final DateTimeRange initialDateRange;
  final Function(DateTimeRange) onDateRangeSelected;

  const DateRangePickerDialog({
    super.key,
    required this.initialDateRange,
    required this.onDateRangeSelected,
  });

  @override
  State<DateRangePickerDialog> createState() => _DateRangePickerDialogState();
}

class _DateRangePickerDialogState extends State<DateRangePickerDialog> {
  late DateTimeRange _selectedRange;

  @override
  void initState() {
    super.initState();
    _selectedRange = widget.initialDateRange;
  }

  void _selectQuickRange(DateTimeRange range) {
    setState(() {
      _selectedRange = range;
    });
  }

  void _applyRange() {
    widget.onDateRangeSelected(_selectedRange);
    Navigator.of(context).pop();
  }

  bool _isRangeEqual(DateTimeRange range1, DateTimeRange range2) {
    // Compare with 1-day tolerance
    return (range1.start.difference(range2.start).inHours.abs() < 24) &&
        (range1.end.difference(range2.end).inHours.abs() < 24);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final now = DateTime.now();

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 500),
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.textPrimary.withOpacity(0.2),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.primary.withOpacity(0.05),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Icon(Icons.date_range, color: theme.primary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Seleccionar Rango de Fechas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.close, color: theme.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rangos Rápidos',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _QuickRangeChip(
                        label: 'Últimas 24 horas',
                        isSelected: _isRangeEqual(
                          _selectedRange,
                          DateTimeRange(
                            start: now.subtract(const Duration(hours: 24)),
                            end: now,
                          ),
                        ),
                        onTap: () => _selectQuickRange(
                          DateTimeRange(
                            start: now.subtract(const Duration(hours: 24)),
                            end: now,
                          ),
                        ),
                        theme: theme,
                      ),
                      _QuickRangeChip(
                        label: 'Últimos 7 días',
                        isSelected: _isRangeEqual(
                          _selectedRange,
                          DateTimeRange(
                            start: now.subtract(const Duration(days: 7)),
                            end: now,
                          ),
                        ),
                        onTap: () => _selectQuickRange(
                          DateTimeRange(
                            start: now.subtract(const Duration(days: 7)),
                            end: now,
                          ),
                        ),
                        theme: theme,
                      ),
                      _QuickRangeChip(
                        label: 'Últimos 14 días',
                        isSelected: _isRangeEqual(
                          _selectedRange,
                          DateTimeRange(
                            start: now.subtract(const Duration(days: 14)),
                            end: now,
                          ),
                        ),
                        onTap: () => _selectQuickRange(
                          DateTimeRange(
                            start: now.subtract(const Duration(days: 14)),
                            end: now,
                          ),
                        ),
                        theme: theme,
                      ),
                      _QuickRangeChip(
                        label: 'Últimos 30 días',
                        isSelected: _isRangeEqual(
                          _selectedRange,
                          DateTimeRange(
                            start: now.subtract(const Duration(days: 30)),
                            end: now,
                          ),
                        ),
                        onTap: () => _selectQuickRange(
                          DateTimeRange(
                            start: now.subtract(const Duration(days: 30)),
                            end: now,
                          ),
                        ),
                        theme: theme,
                      ),
                      _QuickRangeChip(
                        label: 'Últimos 90 días',
                        isSelected: _isRangeEqual(
                          _selectedRange,
                          DateTimeRange(
                            start: now.subtract(const Duration(days: 90)),
                            end: now,
                          ),
                        ),
                        onTap: () => _selectQuickRange(
                          DateTimeRange(
                            start: now.subtract(const Duration(days: 90)),
                            end: now,
                          ),
                        ),
                        theme: theme,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Current Selection Display
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.primary.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today,
                            color: theme.primary, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rango Seleccionado',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_selectedRange.start.day}/${_selectedRange.start.month}/${_selectedRange.start.year} - ${_selectedRange.end.day}/${_selectedRange.end.month}/${_selectedRange.end.year}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: theme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Footer Actions
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: theme.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(color: theme.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _applyRange,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Aplicar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primary,
                      foregroundColor: theme.surface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Quick Range Chip Widget
class _QuickRangeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final AppTheme theme;

  const _QuickRangeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.primary : theme.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? theme.primary : theme.primary.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? theme.surface : theme.primary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
