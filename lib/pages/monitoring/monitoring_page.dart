import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/device_provider.dart';
import '../../theme/theme.dart';
import '../../helpers/constants.dart';
import 'widgets/latency_chart.dart';
import 'widgets/throughput_chart.dart';
import 'widgets/top_devices_chart.dart';
import 'widgets/status_donut_chart.dart';
import 'widgets/live_metrics_panel.dart';

/// MonitoringPage - Página de monitoreo en tiempo real (con secciones expandibles)
///
/// KPIs:
/// - Avg Latency (ms)
/// - Avg Throughput (Mbps)
/// - Packet Loss (%)
/// - Active Devices
///
/// Charts (Expandibles):
/// - Line Chart: Latencia últimas 24h
/// - Line Chart: Throughput últimas 24h
/// - Bar Chart: Top 10 devices por consumo
/// - Donut Chart: Devices por status
/// - Live Metrics Panel
///
/// (Actualización cada 5 segundos - simulado)
class MonitoringPage extends StatefulWidget {
  const MonitoringPage({super.key});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  // Estado de expansión de cada sección (todas expandidas por defecto en desktop)
  bool _latencyExpanded = true;
  bool _throughputExpanded = true;
  bool _topDevicesExpanded = true;
  bool _statusExpanded = true;
  bool _liveMetricsExpanded = true;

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
      padding:
          EdgeInsets.fromLTRB(20, isMobile ? 16 : 20, 20, isMobile ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // KPI Cards - Compact Layout
          Container(
            child: isMobile
                ? Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildCompactKPI(
                        title: 'Latencia',
                        value: '${avgLatency.toStringAsFixed(1)} ms',
                        icon: Icons.schedule,
                        color: _getLatencyColor(avgLatency),
                        theme: theme,
                      ),
                      _buildCompactKPI(
                        title: 'Throughput',
                        value: '${avgThroughput.toStringAsFixed(0)} Mbps',
                        icon: Icons.speed,
                        color: theme.secondary,
                        theme: theme,
                      ),
                      _buildCompactKPI(
                        title: 'Packet Loss',
                        value: '${avgPacketLoss.toStringAsFixed(2)}%',
                        icon: Icons.error_outline,
                        color: _getPacketLossColor(avgPacketLoss),
                        theme: theme,
                      ),
                      _buildCompactKPI(
                        title: 'Activos',
                        value: '$activeDevices',
                        icon: Icons.devices,
                        color: theme.success,
                        theme: theme,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _buildCompactKPI(
                          title: 'Latencia Promedio',
                          value: '${avgLatency.toStringAsFixed(1)}',
                          icon: Icons.schedule,
                          color: _getLatencyColor(avgLatency),
                          subtitle: ' ms',
                          theme: theme,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildCompactKPI(
                          title: 'Throughput Promedio',
                          value: '${avgThroughput.toStringAsFixed(0)}',
                          icon: Icons.speed,
                          color: theme.secondary,
                          subtitle: ' Mbps',
                          theme: theme,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildCompactKPI(
                          title: 'Packet Loss',
                          value: '${avgPacketLoss.toStringAsFixed(2)}%',
                          icon: Icons.error_outline,
                          color: _getPacketLossColor(avgPacketLoss),
                          theme: theme,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildCompactKPI(
                          title: 'Dispositivos Activos',
                          value: '$activeDevices',
                          icon: Icons.devices,
                          color: theme.success,
                          theme: theme,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),

          // Charts con scroll - Secciones expandibles
          Expanded(
            child: SingleChildScrollView(
              child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Column(
      children: [
        // Latencia Chart (expandible)
        _buildExpandableSection(
          title: 'Histórico de Latencia (24h)',
          icon: Icons.timeline,
          isExpanded: _latencyExpanded,
          onToggle: () => setState(() => _latencyExpanded = !_latencyExpanded),
          child: const SizedBox(height: 350, child: LatencyChart()),
        ),
        const SizedBox(height: 16),

        // Throughput Chart (expandible)
        _buildExpandableSection(
          title: 'Histórico de Throughput (24h)',
          icon: Icons.speed,
          isExpanded: _throughputExpanded,
          onToggle: () =>
              setState(() => _throughputExpanded = !_throughputExpanded),
          child: const SizedBox(height: 350, child: ThroughputChart()),
        ),
        const SizedBox(height: 16),

        // Top Devices Chart (expandible)
        _buildExpandableSection(
          title: 'Top 10 Consumidores',
          icon: Icons.bar_chart,
          isExpanded: _topDevicesExpanded,
          onToggle: () =>
              setState(() => _topDevicesExpanded = !_topDevicesExpanded),
          child: const SizedBox(height: 400, child: TopDevicesChart()),
        ),
        const SizedBox(height: 16),

        // Status Donut Chart (expandible)
        _buildExpandableSection(
          title: 'Estado de Dispositivos',
          icon: Icons.pie_chart,
          isExpanded: _statusExpanded,
          onToggle: () => setState(() => _statusExpanded = !_statusExpanded),
          child: const SizedBox(height: 350, child: StatusDonutChart()),
        ),
        const SizedBox(height: 16),

        // Live Metrics Panel (expandible)
        _buildExpandableSection(
          title: 'Métricas en Tiempo Real',
          icon: Icons.sensors,
          isExpanded: _liveMetricsExpanded,
          onToggle: () =>
              setState(() => _liveMetricsExpanded = !_liveMetricsExpanded),
          child: const LiveMetricsPanel(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        // Latencia Chart (expandible)
        _buildExpandableSection(
          title: 'Histórico de Latencia (24h)',
          icon: Icons.timeline,
          isExpanded: _latencyExpanded,
          onToggle: () => setState(() => _latencyExpanded = !_latencyExpanded),
          child: const SizedBox(height: 300, child: LatencyChart()),
        ),
        const SizedBox(height: 16),

        // Throughput Chart (expandible)
        _buildExpandableSection(
          title: 'Histórico de Throughput (24h)',
          icon: Icons.speed,
          isExpanded: _throughputExpanded,
          onToggle: () =>
              setState(() => _throughputExpanded = !_throughputExpanded),
          child: const SizedBox(height: 300, child: ThroughputChart()),
        ),
        const SizedBox(height: 16),

        // Top Devices Chart (expandible)
        _buildExpandableSection(
          title: 'Top 10 Consumidores',
          icon: Icons.bar_chart,
          isExpanded: _topDevicesExpanded,
          onToggle: () =>
              setState(() => _topDevicesExpanded = !_topDevicesExpanded),
          child: const SizedBox(height: 350, child: TopDevicesChart()),
        ),
        const SizedBox(height: 16),

        // Status Donut Chart (expandible)
        _buildExpandableSection(
          title: 'Estado de Dispositivos',
          icon: Icons.pie_chart,
          isExpanded: _statusExpanded,
          onToggle: () => setState(() => _statusExpanded = !_statusExpanded),
          child: const SizedBox(height: 350, child: StatusDonutChart()),
        ),
        const SizedBox(height: 16),

        // Live Metrics Panel (expandible)
        _buildExpandableSection(
          title: 'Métricas en Tiempo Real',
          icon: Icons.sensors,
          isExpanded: _liveMetricsExpanded,
          onToggle: () =>
              setState(() => _liveMetricsExpanded = !_liveMetricsExpanded),
          child: const LiveMetricsPanel(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required IconData icon,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    final theme = AppTheme.of(context);

    return Container(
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
        children: [
          // Header expandible
          InkWell(
            onTap: onToggle,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(icon, color: theme.primary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: theme.textSecondary,
                    size: 24,
                  ),
                ],
              ),
            ),
          ),

          // Content (solo si está expandido)
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: 16,
              ),
              child: child,
            ),
        ],
      ),
    );
  }

  Widget _buildCompactKPI({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
    required AppTheme theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: theme.textPrimary.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
