import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../theme/theme.dart';

/// LatencyChart - Line Chart con histórico de latencia (últimas 24 horas simuladas)
///
/// Muestra:
/// - Line chart con datos de latencia por hora
/// - Eje X: Horas (0-23)
/// - Eje Y: Latencia (ms)
/// - Color verde si < 20ms, amarillo si < 50ms, rojo si >= 50ms
class LatencyChart extends StatelessWidget {
  const LatencyChart({super.key});

  // Generar datos simulados de latencia para las últimas 24 horas
  List<_LatencyData> _generateMockData() {
    final now = DateTime.now();
    final data = <_LatencyData>[];

    for (int i = 0; i < 24; i++) {
      final hour = DateTime(now.year, now.month, now.day, i);
      // Simular latencia: más alta durante horas pico (8-10am, 6-9pm)
      double latency;
      if (i >= 8 && i <= 10) {
        latency = 30 + (i - 8) * 5 + (i % 2 == 0 ? 3 : -2);
      } else if (i >= 18 && i <= 21) {
        latency = 35 + (i - 18) * 4 + (i % 2 == 0 ? 2 : -3);
      } else if (i >= 0 && i <= 6) {
        latency = 10 + i * 1.5 + (i % 2 == 0 ? 1 : -1);
      } else {
        latency = 20 + (i % 3) * 2 + (i % 2 == 0 ? 2 : -1);
      }

      data.add(_LatencyData(hour, latency));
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
              Icon(Icons.timeline, color: theme.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Latencia Promedio (Últimas 24 Horas)',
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
              primaryXAxis: CategoryAxis(
                majorGridLines: const MajorGridLines(width: 0),
                labelStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
                axisLine: AxisLine(color: theme.border),
              ),
              primaryYAxis: NumericAxis(
                title: AxisTitle(
                  text: 'Latencia (ms)',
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
                maximum: 60,
                interval: 10,
              ),
              series: <CartesianSeries<_LatencyData, String>>[
                LineSeries<_LatencyData, String>(
                  dataSource: data,
                  xValueMapper: (_LatencyData data, _) =>
                      '${data.time.hour}:00',
                  yValueMapper: (_LatencyData data, _) => data.latency,
                  color: theme.secondary,
                  width: 3,
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    color: theme.secondary,
                    borderColor: theme.surface,
                    borderWidth: 2,
                    height: 6,
                    width: 6,
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: false,
                    textStyle:
                        TextStyle(color: theme.textSecondary, fontSize: 10),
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
              ),
            ),
          ),

          // Legend/Info
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('< 20ms', const Color(0xFF059669), theme),
              const SizedBox(width: 20),
              _buildLegendItem('20-50ms', const Color(0xFFF59E0B), theme),
              const SizedBox(width: 20),
              _buildLegendItem('> 50ms', const Color(0xFFDC2626), theme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, AppTheme theme) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

/// Data class para latencia
class _LatencyData {
  _LatencyData(this.time, this.latency);
  final DateTime time;
  final double latency;
}
