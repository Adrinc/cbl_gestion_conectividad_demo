import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../providers/device_provider.dart';
import '../../../theme/theme.dart';

/// TopDevicesChart - Bar Chart con los Top 10 dispositivos por consumo de ancho de banda
///
/// Muestra:
/// - Horizontal bar chart
/// - Top 10 devices ordenados por downloadSpeed + uploadSpeed
/// - Eje X: Bandwidth (Mbps)
/// - Eje Y: Device Serial
class TopDevicesChart extends StatelessWidget {
  const TopDevicesChart({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();

    // Obtener top 10 devices por bandwidth consumption (download + upload)
    final sortedDevices = deviceProvider.devices.toList()
      ..sort((a, b) {
        final aTotal = a.downloadSpeed + a.uploadSpeed;
        final bTotal = b.downloadSpeed + b.uploadSpeed;
        return bTotal.compareTo(aTotal);
      });

    final top10 = sortedDevices.take(10).map((device) {
      return _DeviceBandwidthData(
        device.serial,
        device.downloadSpeed + device.uploadSpeed,
      );
    }).toList();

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
              Icon(Icons.bar_chart, color: theme.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Top 10 Dispositivos por Consumo',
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
                labelStyle: TextStyle(color: theme.textSecondary, fontSize: 11),
                axisLine: AxisLine(color: theme.border),
              ),
              primaryYAxis: NumericAxis(
                title: AxisTitle(
                  text: 'Ancho de Banda Total (Mbps)',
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
              ),
              series: <CartesianSeries<_DeviceBandwidthData, dynamic>>[
                BarSeries<_DeviceBandwidthData, dynamic>(
                  dataSource: top10,
                  xValueMapper: (_DeviceBandwidthData data, _) => data.serial,
                  yValueMapper: (_DeviceBandwidthData data, _) =>
                      data.bandwidth,
                  color: theme.accent,
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: true,
                    textStyle: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    labelAlignment: ChartDataLabelAlignment.outer,
                    builder: (dynamic data, dynamic point, dynamic series,
                        int pointIndex, int seriesIndex) {
                      return Text(
                        '${data.bandwidth.toStringAsFixed(0)} Mbps',
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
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
                format: 'point.y: point.x Mbps',
              ),
            ),
          ),

          // Info
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, size: 14, color: theme.textSecondary),
              const SizedBox(width: 6),
              Text(
                'Suma de velocidades de descarga y carga',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Data class para bandwidth por device
class _DeviceBandwidthData {
  _DeviceBandwidthData(this.serial, this.bandwidth);
  final String serial;
  final double bandwidth;
}
