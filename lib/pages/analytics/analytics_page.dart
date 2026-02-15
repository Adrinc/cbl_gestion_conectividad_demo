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
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      builder: (context, child) {
        final theme = AppTheme.of(context);
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: theme.primary,
              secondary: theme.secondary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _dateRange) {
      setState(() {
        _dateRange = picked;
      });
    }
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
            // Header with Export Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Network Analytics',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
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
                // Date Range Picker
                OutlinedButton.icon(
                  onPressed: _selectDateRange,
                  icon: Icon(Icons.date_range, color: theme.primary, size: 18),
                  label: Text(
                    _dateRange != null
                        ? '${_dateRange!.start.day}/${_dateRange!.start.month} - ${_dateRange!.end.day}/${_dateRange!.end.month}'
                        : 'Rango de Fechas',
                    style: TextStyle(color: theme.textPrimary),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: theme.border),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),

                // Device Type Filter
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.border),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedDeviceType,
                    underline: const SizedBox(),
                    icon: Icon(Icons.arrow_drop_down, color: theme.primary),
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(
                          'Todos los tipos',
                          style: TextStyle(color: theme.textPrimary),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'modem',
                        child: Text(
                          'Modems',
                          style: TextStyle(color: theme.textPrimary),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'router',
                        child: Text(
                          'Routers',
                          style: TextStyle(color: theme.textPrimary),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'gateway',
                        child: Text(
                          'Gateways',
                          style: TextStyle(color: theme.textPrimary),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedDeviceType = value;
                        });
                      }
                    },
                  ),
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
                : GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: 1.5,
                    children: [
                      ConsumptionChart(metrics: historicalMetrics),
                      HealthScoreChart(metrics: historicalMetrics),
                      const LocationConsumptionChart(),
                      const DeviceTypePerformanceChart(),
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
