import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../helpers/constants.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import 'widgets/consumption_chart.dart';
import 'widgets/device_type_performance_chart.dart';
import 'widgets/health_score_chart.dart';
import 'widgets/location_consumption_chart.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  DateTimeRange? _dateRange;
  String _selectedDeviceType = 'all'; // all, modem, router, gateway

  @override
  void initState() {
    super.initState();
    // Default to last 24 hours
    _dateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(hours: 24)),
      end: DateTime.now(),
    );
  }

  Future<void> _selectDateRange() async {
    await showDialog(
      context: context,
      builder: (context) => _CustomDateRangePickerDialog(
        initialDateRange: _dateRange!,
        onDateRangeSelected: (range) {
          setState(() {
            _dateRange = range;
          });
        },
      ),
    );
  }

  void _handleExport() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.download, color: AppTheme.of(context).surface),
            const SizedBox(width: 12),
            const Text('Exportando reporte de analytics...'),
          ],
        ),
        backgroundColor: AppTheme.of(context).success,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final analyticsProvider = context.watch<AnalyticsProvider>();
    final deviceWidth = MediaQuery.of(context).size.width;
    final isMobile = deviceWidth <= mobileSize;

    final metrics = analyticsProvider.currentMetrics;
    final historicalMetrics = analyticsProvider.historicalMetrics;

    // Calculate KPIs
    final avgHealthScore = metrics?.networkHealthScore ?? 0.0;
    final totalUptimePercent = metrics?.onlinePercentage ?? 0.0;

    // Calculate total data transferred (GB) - sum of throughput over time
    final totalDataTransferredGB = historicalMetrics.fold<double>(
          0.0,
          (sum, m) =>
              sum +
              (m.averageThroughput / 8), // Convert Mbps to MB/s, then to GB
        ) /
        1024; // MB to GB

    // Peak consumption
    final peakConsumption = historicalMetrics.isNotEmpty
        ? historicalMetrics
            .map((m) => m.averageThroughput)
            .reduce((a, b) => a > b ? a : b)
        : 0.0;

    return Scaffold(
      backgroundColor: theme.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Export Button
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: _handleExport,
                  icon: const Icon(Icons.download, size: 18),
                  label: Text(isMobile ? 'Exportar' : 'Exportar Reporte'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.success,
                    foregroundColor: theme.surface,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // KPI Cards
            isMobile
                ? Column(
                    children: [
                      _buildKpiCard(
                        theme,
                        'Health Score Promedio',
                        '${avgHealthScore.toStringAsFixed(1)}%',
                        Icons.favorite,
                        theme.success,
                      ),
                      const SizedBox(height: 12),
                      _buildKpiCard(
                        theme,
                        'Uptime Total',
                        '${totalUptimePercent.toStringAsFixed(1)}%',
                        Icons.access_time,
                        theme.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildKpiCard(
                        theme,
                        'Datos Transferidos',
                        '${totalDataTransferredGB.toStringAsFixed(2)} GB',
                        Icons.cloud_download,
                        theme.secondary,
                      ),
                      const SizedBox(height: 12),
                      _buildKpiCard(
                        theme,
                        'Consumo Pico',
                        '${peakConsumption.toStringAsFixed(0)} Mbps',
                        Icons.trending_up,
                        theme.accent,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          theme,
                          'Health Score Promedio',
                          '${avgHealthScore.toStringAsFixed(1)}%',
                          Icons.favorite,
                          theme.success,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme,
                          'Uptime Total',
                          '${totalUptimePercent.toStringAsFixed(1)}%',
                          Icons.access_time,
                          theme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme,
                          'Datos Transferidos',
                          '${totalDataTransferredGB.toStringAsFixed(2)} GB',
                          Icons.cloud_download,
                          theme.secondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme,
                          'Consumo Pico',
                          '${peakConsumption.toStringAsFixed(0)} Mbps',
                          Icons.trending_up,
                          theme.accent,
                        ),
                      ),
                    ],
                  ),

            const SizedBox(height: 24),

            // Filters Section
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // Date Range Picker - Custom Professional
                _CustomDateRangeButton(
                  dateRange: _dateRange!,
                  onTap: _selectDateRange,
                  theme: theme,
                ),

                // Device Type Filter - Custom Professional
                _CustomDropdownButton(
                  value: _selectedDeviceType,
                  theme: theme,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedDeviceType = value;
                      });
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Charts Grid
            isMobile
                ? Column(
                    children: [
                      ConsumptionChart(metrics: historicalMetrics),
                      const SizedBox(height: 20),
                      HealthScoreChart(metrics: historicalMetrics),
                      const SizedBox(height: 20),
                      const LocationConsumptionChart(),
                      const SizedBox(height: 20),
                      const DeviceTypePerformanceChart(),
                    ],
                  )
                : Column(
                    children: [
                      // Row 1: Consumption + Health Score
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ConsumptionChart(metrics: historicalMetrics),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: HealthScoreChart(metrics: historicalMetrics),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Row 2: Location + Device Type
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: const LocationConsumptionChart(),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: const DeviceTypePerformanceChart(),
                          ),
                        ],
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(
    AppTheme theme,
    String label,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: theme.textPrimary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CUSTOM DATE RANGE BUTTON
// ============================================================================
class _CustomDateRangeButton extends StatelessWidget {
  final DateTimeRange dateRange;
  final VoidCallback onTap;
  final AppTheme theme;

  const _CustomDateRangeButton({
    required this.dateRange,
    required this.onTap,
    required this.theme,
  });

  String _formatDateRange() {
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

    final startDay = dateRange.start.day;
    final startMonth = months[dateRange.start.month - 1];
    final endDay = dateRange.end.day;
    final endMonth = months[dateRange.end.month - 1];

    return '$startDay $startMonth - $endDay $endMonth';
  }

  @override
  Widget build(BuildContext context) {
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

// ============================================================================
// CUSTOM DROPDOWN BUTTON
// ============================================================================
class _CustomDropdownButton extends StatefulWidget {
  final String value;
  final AppTheme theme;
  final ValueChanged<String?> onChanged;

  const _CustomDropdownButton({
    required this.value,
    required this.theme,
    required this.onChanged,
  });

  @override
  State<_CustomDropdownButton> createState() => _CustomDropdownButtonState();
}

class _CustomDropdownButtonState extends State<_CustomDropdownButton> {
  bool _isExpanded = false;
  final _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  final _options = [
    {
      'value': 'all',
      'label': 'Todos los tipos',
      'icon': Icons.devices,
    },
    {
      'value': 'modem',
      'label': 'Modems',
      'icon': Icons.router,
    },
    {
      'value': 'router',
      'label': 'Routers',
      'icon': Icons.settings_input_antenna,
    },
    {
      'value': 'gateway',
      'label': 'Gateways',
      'icon': Icons.hub,
    },
  ];

  String _getLabelForValue(String value) {
    return _options.firstWhere((opt) => opt['value'] == value)['label']
        as String;
  }

  IconData _getIconForValue(String value) {
    return _options.firstWhere((opt) => opt['value'] == value)['icon']
        as IconData;
  }

  void _toggleDropdown() {
    if (_isExpanded) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() {
      _isExpanded = true;
    });
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() {
      _isExpanded = false;
    });
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;

    return OverlayEntry(
      builder: (context) => GestureDetector(
        onTap: _closeDropdown,
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(0.0, size.height + 8.0),
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: widget.theme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: widget.theme.border),
                      boxShadow: [
                        BoxShadow(
                          color: widget.theme.textPrimary.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: _options.map((option) {
                        final isSelected = option['value'] == widget.value;
                        return InkWell(
                          onTap: () {
                            widget.onChanged(option['value'] as String);
                            _closeDropdown();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? widget.theme.primary.withOpacity(0.08)
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  option['icon'] as IconData,
                                  size: 20,
                                  color: isSelected
                                      ? widget.theme.primary
                                      : widget.theme.textSecondary,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  option['label'] as String,
                                  style: TextStyle(
                                    color: isSelected
                                        ? widget.theme.primary
                                        : widget.theme.textPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    fontSize: 14,
                                  ),
                                ),
                                if (isSelected) ...[
                                  const Spacer(),
                                  Icon(
                                    Icons.check,
                                    size: 18,
                                    color: widget.theme.primary,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _closeDropdown();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        onTap: _toggleDropdown,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _isExpanded
                ? widget.theme.secondary.withOpacity(0.08)
                : widget.theme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _isExpanded ? widget.theme.secondary : widget.theme.border,
              width: _isExpanded ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getIconForValue(widget.value),
                color: _isExpanded
                    ? widget.theme.secondary
                    : widget.theme.textSecondary,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                _getLabelForValue(widget.value),
                style: TextStyle(
                  color: _isExpanded
                      ? widget.theme.secondary
                      : widget.theme.textPrimary,
                  fontWeight: _isExpanded ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                _isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: _isExpanded
                    ? widget.theme.secondary
                    : widget.theme.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// CUSTOM DATE RANGE PICKER DIALOG
// ============================================================================
class _CustomDateRangePickerDialog extends StatefulWidget {
  final DateTimeRange initialDateRange;
  final Function(DateTimeRange) onDateRangeSelected;

  const _CustomDateRangePickerDialog({
    required this.initialDateRange,
    required this.onDateRangeSelected,
  });

  @override
  State<_CustomDateRangePickerDialog> createState() =>
      _CustomDateRangePickerDialogState();
}

class _CustomDateRangePickerDialogState
    extends State<_CustomDateRangePickerDialog> {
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
                  Text(
                    'Seleccionar Rango de Fechas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                  const Spacer(),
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
                  // Quick Selection Buttons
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

  bool _isRangeEqual(DateTimeRange range1, DateTimeRange range2) {
    // Compare with 1-day tolerance
    return (range1.start.difference(range2.start).inHours.abs() < 24) &&
        (range1.end.difference(range2.end).inHours.abs() < 24);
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
