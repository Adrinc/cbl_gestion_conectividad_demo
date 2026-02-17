import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';

/// DeviceTypePerformanceChart - Comparison chart showing performance by device type
class DeviceTypePerformanceChart extends StatelessWidget {
  const DeviceTypePerformanceChart({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();

    // Group devices by model and calculate avg metrics
    final modelStats = <String, _ModelStats>{};

    for (var device in deviceProvider.devices) {
      if (!modelStats.containsKey(device.model)) {
        modelStats[device.model] = _ModelStats(
          model: device.model,
          totalLatency: 0,
          totalThroughput: 0,
          count: 0,
        );
      }

      final stats = modelStats[device.model]!;
      stats.totalLatency += device.latency;
      stats.totalThroughput += device.downloadSpeed;
      stats.count++;
    }

    // Calculate averages and sort
    final performanceData = modelStats.values.map((stats) {
      return _DevicePerformance(
        model: stats.model,
        avgLatency: stats.totalLatency / stats.count,
        avgThroughput: stats.totalThroughput / stats.count,
      );
    }).toList()
      ..sort((a, b) => b.avgThroughput.compareTo(a.avgThroughput));

    // Take top 6
    final topPerformers = performanceData.take(6).toList();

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.devices, color: theme.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Rendimiento por Tipo de Dispositivo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Chart
          SizedBox(
            height: 400,
            child: topPerformers.isEmpty
                ? Center(
                    child: Text(
                      'No hay datos disponibles',
                      style: TextStyle(color: theme.textSecondary),
                    ),
                  )
                : SfCartesianChart(
                    plotAreaBorderWidth: 0,
                    primaryXAxis: CategoryAxis(
                      majorGridLines: const MajorGridLines(width: 0),
                      labelStyle: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 9,
                      ),
                      labelRotation: -45,
                    ),
                    primaryYAxis: NumericAxis(
                      name: 'throughput',
                      title: AxisTitle(
                        text: 'Throughput (Mbps)',
                        textStyle: TextStyle(
                          color: theme.secondary,
                          fontSize: 12,
                        ),
                      ),
                      labelStyle: TextStyle(
                        color: theme.secondary,
                        fontSize: 10,
                      ),
                      majorGridLines: MajorGridLines(
                        color: theme.border,
                        width: 0.5,
                      ),
                    ),
                    axes: <ChartAxis>[
                      NumericAxis(
                        name: 'latency',
                        opposedPosition: true,
                        title: AxisTitle(
                          text: 'Latency (ms)',
                          textStyle: TextStyle(
                            color: theme.warning,
                            fontSize: 12,
                          ),
                        ),
                        labelStyle: TextStyle(
                          color: theme.warning,
                          fontSize: 10,
                        ),
                        majorGridLines: const MajorGridLines(width: 0),
                      ),
                    ],
                    legend: Legend(
                      isVisible: true,
                      position: LegendPosition.bottom,
                      textStyle: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    tooltipBehavior: TooltipBehavior(enable: true),
                    series: <CartesianSeries>[
                      ColumnSeries<_DevicePerformance, String>(
                        dataSource: topPerformers,
                        xValueMapper: (_DevicePerformance data, _) =>
                            data.model,
                        yValueMapper: (_DevicePerformance data, _) =>
                            data.avgThroughput,
                        name: 'Throughput',
                        yAxisName: 'throughput',
                        color: theme.secondary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                        animationDuration:
                            0, // Sin animación para evitar disposed errors
                      ),
                      LineSeries<_DevicePerformance, String>(
                        dataSource: topPerformers,
                        xValueMapper: (_DevicePerformance data, _) =>
                            data.model,
                        yValueMapper: (_DevicePerformance data, _) =>
                            data.avgLatency,
                        name: 'Latency',
                        yAxisName: 'latency',
                        color: theme.warning,
                        width: 3,
                        markerSettings: MarkerSettings(
                          isVisible: true,
                          color: theme.warning,
                          borderColor: theme.surface,
                          borderWidth: 2,
                          height: 8,
                          width: 8,
                        ),
                        animationDuration:
                            0, // Sin animación para evitar disposed errors
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ModelStats {
  final String model;
  double totalLatency;
  double totalThroughput;
  int count;

  _ModelStats({
    required this.model,
    required this.totalLatency,
    required this.totalThroughput,
    required this.count,
  });
}

class _DevicePerformance {
  final String model;
  final double avgLatency;
  final double avgThroughput;

  _DevicePerformance({
    required this.model,
    required this.avgLatency,
    required this.avgThroughput,
  });
}
