import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../theme/theme.dart';

/// ThroughputChart - Line Chart con throughput (velocidad) últimas 24 horas
///
/// Muestra:
/// - Dual line chart: Download y Upload speeds
/// - Eje X: Horas (0-23)
/// - Eje Y: Throughput (Mbps)
/// - Verde para download, azul para upload
class ThroughputChart extends StatelessWidget {
  const ThroughputChart({super.key});

  // Generar datos simulados de throughput para las últimas 24 horas
  List<_ThroughputData> _generateMockData() {
    final now = DateTime.now();
    final data = <_ThroughputData>[];

    for (int i = 0; i < 24; i++) {
      final hour = DateTime(now.year, now.month, now.day, i);

      // Simular throughput: mayor durante horas pico (8-10am, 6-9pm)
      double download;
      double upload;

      if (i >= 8 && i <= 10) {
        download = 850 + (i - 8) * 50 + (i % 2 == 0 ? 30 : -20);
        upload = 180 + (i - 8) * 10 + (i % 2 == 0 ? 5 : -5);
      } else if (i >= 18 && i <= 21) {
        download = 920 + (i - 18) * 40 + (i % 2 == 0 ? 25 : -15);
        upload = 195 + (i - 18) * 8 + (i % 2 == 0 ? 7 : -3);
      } else if (i >= 0 && i <= 6) {
        download = 400 + i * 30 + (i % 2 == 0 ? 20 : -10);
        upload = 90 + i * 6 + (i % 2 == 0 ? 4 : -2);
      } else {
        download = 650 + (i % 3) * 40 + (i % 2 == 0 ? 30 : -20);
        upload = 140 + (i % 3) * 10 + (i % 2 == 0 ? 8 : -4);
      }

      data.add(_ThroughputData(hour, download, upload));
    }

    return data;
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final data = _generateMockData();

    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.speed, color: theme.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Throughput (Últimas 24 Horas)',
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Chart
          Expanded(
            child: SfCartesianChart(
              plotAreaBorderWidth: 0,
              legend: Legend(
                isVisible: true,
                position: LegendPosition.bottom,
                textStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
              ),
              primaryXAxis: CategoryAxis(
                majorGridLines: const MajorGridLines(width: 0),
                labelStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
                axisLine: AxisLine(color: theme.border),
              ),
              primaryYAxis: NumericAxis(
                title: AxisTitle(
                  text: 'Throughput (Mbps)',
                  textStyle: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                majorGridLines: MajorGridLines(
                  width: 1,
                  color: theme.border.withOpacity(0.3),
                ),
                labelStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
                axisLine: AxisLine(color: theme.border),
                minimum: 0,
                maximum: 1200,
                interval: 200,
              ),
              series: <CartesianSeries<_ThroughputData, String>>[
                // Download Speed
                LineSeries<_ThroughputData, String>(
                  name: 'Download',
                  dataSource: data,
                  xValueMapper: (_ThroughputData data, _) =>
                      '${data.time.hour}:00',
                  yValueMapper: (_ThroughputData data, _) => data.download,
                  color: const Color(0xFF059669), // Green
                  width: 3,
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    color: const Color(0xFF059669),
                    borderColor: theme.surface,
                    borderWidth: 2,
                    height: 6,
                    width: 6,
                  ),
                  animationDuration:
                      0, // Sin animación para evitar disposed errors
                ),
                // Upload Speed
                LineSeries<_ThroughputData, String>(
                  name: 'Upload',
                  dataSource: data,
                  xValueMapper: (_ThroughputData data, _) =>
                      '${data.time.hour}:00',
                  yValueMapper: (_ThroughputData data, _) => data.upload,
                  color: theme.secondary, // Blue
                  width: 3,
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    color: theme.secondary,
                    borderColor: theme.surface,
                    borderWidth: 2,
                    height: 6,
                    width: 6,
                  ),
                  animationDuration:
                      0, // Sin animación para evitar disposed errors
                ),
              ],
              tooltipBehavior: TooltipBehavior(
                enable: true,
                color: theme.surface,
                textStyle: TextStyle(color: theme.textPrimary),
                borderColor: theme.border,
                borderWidth: 1,
                format: 'point.x : point.y Mbps',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Data class para throughput
class _ThroughputData {
  _ThroughputData(this.time, this.download, this.upload);
  final DateTime time;
  final double download;
  final double upload;
}
