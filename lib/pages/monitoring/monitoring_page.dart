import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/device_provider.dart';
import '../../theme/theme.dart';
import '../../helpers/constants.dart';
import '../../widgets/kpi_card.dart';
import 'widgets/latency_chart.dart';
import 'widgets/throughput_chart.dart';
import 'widgets/top_devices_chart.dart';
import 'widgets/status_donut_chart.dart';
import 'widgets/live_metrics_panel.dart';

/// MonitoringPage - Página de monitoreo en tiempo real
///
/// KPIs:
/// - Avg Latency (ms)
/// - Avg Throughput (Mbps)
/// - Packet Loss (%)
/// - Active Devices
///
/// Charts:
/// - Line Chart: Latencia últimas 24h
/// - Line Chart: Throughput últimas 24h
/// - Bar Chart: Top 10 devices por consumo
/// - Donut Chart: Devices por status
///
/// Live Metrics Panel:
/// - Current network load
/// - Peak usage time
/// - Slowest devices
/// - Highest consumers
/// (Actualización cada 5 segundos - simulado)
class MonitoringPage extends StatelessWidget {
  const MonitoringPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= mobileSize;

    // Calcular métricas agregadas
    final avgLatency = deviceProvider.devices.isEmpty
        ? 0.0
        : deviceProvider.devices.map((d) => d.latency).reduce((a, b) => a + b) /
            deviceProvider.devices.length;

    final avgThroughput = deviceProvider.devices.isEmpty
        ? 0.0
        : deviceProvider.devices
                .map((d) => d.downloadSpeed + d.uploadSpeed)
                .reduce((a, b) => a + b) /
            deviceProvider.devices.length;

    final avgPacketLoss = deviceProvider.devices.isEmpty
        ? 0.0
        : deviceProvider.devices
                .map((d) => d.packetLoss)
                .reduce((a, b) => a + b) /
            deviceProvider.devices.length;

    final activeDevices = deviceProvider.onlineDevices;

    Color _getLatencyColor(double latency) {
      if (latency < 20) return const Color(0xFF059669);
      if (latency < 50) return const Color(0xFFF59E0B);
      return const Color(0xFFDC2626);
    }

    Color _getPacketLossColor(double loss) {
      if (loss < 1) return const Color(0xFF059669);
      if (loss < 3) return const Color(0xFFF59E0B);
      return const Color(0xFFDC2626);
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // KPI Cards
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              KPICard(
                title: 'Latencia Promedio',
                value: '${avgLatency.toStringAsFixed(1)} ms',
                icon: Icons.schedule,
                color: _getLatencyColor(avgLatency),
                trend: null,
              ),
              KPICard(
                title: 'Throughput Promedio',
                value: '${avgThroughput.toStringAsFixed(1)} Mbps',
                icon: Icons.speed,
                color: theme.secondary,
                trend: null,
              ),
              KPICard(
                title: 'Packet Loss',
                value: '${avgPacketLoss.toStringAsFixed(2)}%',
                icon: Icons.error_outline,
                color: _getPacketLossColor(avgPacketLoss),
                trend: null,
              ),
              KPICard(
                title: 'Dispositivos Activos',
                value: '$activeDevices',
                icon: Icons.devices,
                color: theme.success,
                trend: null,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Charts Grid
          Expanded(
            child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Column(
      children: [
        // Top Row: Line Charts
        Expanded(
          flex: 2,
          child: Row(
            children: [
              const Expanded(child: LatencyChart()),
              const SizedBox(width: 16),
              const Expanded(child: ThroughputChart()),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Middle Row: Bar Chart + Donut Chart
        Expanded(
          flex: 2,
          child: Row(
            children: [
              const Expanded(flex: 3, child: TopDevicesChart()),
              const SizedBox(width: 16),
              const Expanded(flex: 2, child: StatusDonutChart()),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Bottom Row: Live Metrics Panel
        const Expanded(
          flex: 2,
          child: LiveMetricsPanel(),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(
            height: 300,
            child: LatencyChart(),
          ),
          const SizedBox(height: 16),
          const SizedBox(
            height: 300,
            child: ThroughputChart(),
          ),
          const SizedBox(height: 16),
          const SizedBox(
            height: 350,
            child: TopDevicesChart(),
          ),
          const SizedBox(height: 16),
          const SizedBox(
            height: 350,
            child: StatusDonutChart(),
          ),
          const SizedBox(height: 16),
          const SizedBox(
            height: 450,
            child: LiveMetricsPanel(),
          ),
        ],
      ),
    );
  }
}
