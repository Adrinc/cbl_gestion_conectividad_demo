import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../models/models.dart';
import '../../../theme/theme.dart';

/// ConsumptionChart - Area chart showing network consumption over time (24h)
class ConsumptionChart extends StatelessWidget {
  final List<NetworkMetrics> metrics;

  const ConsumptionChart({
    super.key,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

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
              Icon(Icons.area_chart, color: theme.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Consumo de Red (24h)',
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
            height: 250,
            child: metrics.isEmpty
                ? Center(
                    child: Text(
                      'No hay datos disponibles',
                      style: TextStyle(color: theme.textSecondary),
                    ),
                  )
                : SfCartesianChart(
                    plotAreaBorderWidth: 0,
                    primaryXAxis: DateTimeAxis(
                      majorGridLines: const MajorGridLines(width: 0),
                      labelStyle: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 10,
                      ),
                      dateFormat: intl.DateFormat('HH:mm'),
                    ),
                    primaryYAxis: NumericAxis(
                      title: AxisTitle(
                        text: 'Throughput (Mbps)',
                        textStyle: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      labelStyle: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 10,
                      ),
                      majorGridLines: MajorGridLines(
                        color: theme.border,
                        width: 0.5,
                      ),
                    ),
                    tooltipBehavior: TooltipBehavior(
                      enable: true,
                      format: 'point.x : point.y Mbps',
                    ),
                    series: <CartesianSeries<NetworkMetrics, DateTime>>[
                      AreaSeries<NetworkMetrics, DateTime>(
                        dataSource: metrics,
                        xValueMapper: (NetworkMetrics m, _) => m.timestamp,
                        yValueMapper: (NetworkMetrics m, _) =>
                            m.averageThroughput,
                        name: 'Throughput',
                        gradient: LinearGradient(
                          colors: [
                            theme.secondary.withOpacity(0.5),
                            theme.secondary.withOpacity(0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderColor: theme.secondary,
                        borderWidth: 2,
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
