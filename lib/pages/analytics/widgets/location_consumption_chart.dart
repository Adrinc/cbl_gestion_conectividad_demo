import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';

/// LocationConsumptionChart - Bar chart showing consumption by location
class LocationConsumptionChart extends StatelessWidget {
  const LocationConsumptionChart({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final locationProvider = context.watch<LocationProvider>();
    final deviceProvider = context.watch<DeviceProvider>();

    // Calculate consumption per location
    final locationData = <_LocationData>[];
    for (var location in locationProvider.locations) {
      // Get devices in this location
      final devicesInLocation = deviceProvider.devices
          .where((d) => d.locationId == location.id)
          .toList();

      // Calculate total throughput
      final totalThroughput = devicesInLocation.fold<double>(
        0.0,
        (sum, device) => sum + device.downloadSpeed + device.uploadSpeed,
      );

      locationData.add(_LocationData(
        name: location.name,
        consumption: totalThroughput,
      ));
    }

    // Sort by consumption descending
    locationData.sort((a, b) => b.consumption.compareTo(a.consumption));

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
              Icon(Icons.location_on, color: theme.accent, size: 24),
              const SizedBox(width: 12),
              Text(
                'Consumo por Ubicación',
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
            child: locationData.isEmpty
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
                        fontSize: 10,
                      ),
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
                    series: <CartesianSeries<_LocationData, String>>[
                      ColumnSeries<_LocationData, String>(
                        dataSource: locationData,
                        xValueMapper: (_LocationData data, _) => data.name,
                        yValueMapper: (_LocationData data, _) =>
                            data.consumption,
                        name: 'Consumo',
                        gradient: LinearGradient(
                          colors: [
                            theme.accent,
                            theme.accent.withOpacity(0.6),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                        dataLabelSettings: DataLabelSettings(
                          isVisible: true,
                          labelAlignment: ChartDataLabelAlignment.top,
                          textStyle: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 10,
                          ),
                          builder:
                              (data, point, series, pointIndex, seriesIndex) {
                            final value = data as _LocationData;
                            return Text(
                              '${value.consumption.toStringAsFixed(0)} Mbps',
                              style: TextStyle(
                                color: theme.textSecondary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          },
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

class _LocationData {
  final String name;
  final double consumption;

  _LocationData({
    required this.name,
    required this.consumption,
  });
}
