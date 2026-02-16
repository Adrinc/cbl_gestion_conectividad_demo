import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../providers/device_provider.dart';
import '../../../theme/theme.dart';

/// StatusDonutChart - Donut Chart con distribución de dispositivos por estado
///
/// Muestra:
/// - Donut chart con segmentos por status
/// - Online (verde), Offline (rojo), Degraded (amarillo), Suspended (gris), Rebooting (azul)
/// - Número total en el centro
/// - Leyenda con porcentajes
class StatusDonutChart extends StatelessWidget {
  const StatusDonutChart({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();

    // Agrupar devices por status
    final statusCounts = <String, int>{};
    for (var device in deviceProvider.devices) {
      statusCounts[device.status] = (statusCounts[device.status] ?? 0) + 1;
    }

    // Convertir a lista de datos para el chart
    final chartData = statusCounts.entries.map((entry) {
      Color color;
      switch (entry.key.toLowerCase()) {
        case 'online':
          color = const Color(0xFF059669);
          break;
        case 'offline':
          color = const Color(0xFFDC2626);
          break;
        case 'degraded':
          color = const Color(0xFFF59E0B);
          break;
        case 'suspended':
          color = const Color(0xFF64748B);
          break;
        case 'rebooting':
          color = theme.secondary;
          break;
        default:
          color = theme.neutral;
      }

      return _StatusData(
        entry.key,
        entry.value,
        color,
      );
    }).toList();

    final totalDevices = deviceProvider.totalDevices;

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
              Icon(Icons.pie_chart, color: theme.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Dispositivos por Estado',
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
            child: SfCircularChart(
              legend: Legend(
                isVisible: true,
                position: LegendPosition.bottom,
                overflowMode: LegendItemOverflowMode.wrap,
                textStyle: TextStyle(color: theme.textSecondary, fontSize: 12),
                legendItemBuilder:
                    (String name, dynamic series, dynamic point, int index) {
                  final data = chartData[index];
                  final percentage =
                      ((data.count / totalDevices) * 100).toStringAsFixed(1);
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: data.color,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${_getStatusLabel(data.status)} (${data.count}) - $percentage%',
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              annotations: <CircularChartAnnotation>[
                CircularChartAnnotation(
                  widget: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$totalDevices',
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Dispositivos',
                        style: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              series: <CircularSeries<_StatusData, String>>[
                DoughnutSeries<_StatusData, String>(
                  dataSource: chartData,
                  xValueMapper: (_StatusData data, _) => data.status,
                  yValueMapper: (_StatusData data, _) => data.count,
                  pointColorMapper: (_StatusData data, _) => data.color,
                  innerRadius: '70%',
                  radius: '90%',
                  dataLabelSettings: DataLabelSettings(
                    isVisible: false,
                    textStyle: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  animationDuration:
                      0, // Sin animación para evitar disposed errors
                  enableTooltip: true,
                ),
              ],
              tooltipBehavior: TooltipBehavior(
                enable: true,
                color: theme.surface,
                textStyle: TextStyle(color: theme.textPrimary),
                borderColor: theme.border,
                borderWidth: 1,
                format: 'point.x: point.y dispositivos',
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'online':
        return 'Online';
      case 'offline':
        return 'Offline';
      case 'degraded':
        return 'Degraded';
      case 'suspended':
        return 'Suspended';
      case 'rebooting':
        return 'Rebooting';
      default:
        return status;
    }
  }
}

/// Data class para status
class _StatusData {
  _StatusData(this.status, this.count, this.color);
  final String status;
  final int count;
  final Color color;
}
