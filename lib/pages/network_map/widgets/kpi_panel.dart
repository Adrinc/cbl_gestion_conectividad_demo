import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/models/models.dart';

/// Panel KPI flotante para mostrar métricas principales del mapa
class KPIPanel extends StatelessWidget {
  final int totalDevices;
  final int onlineDevices;
  final int offlineDevices;
  final int degradedDevices;
  final int activeAlerts;
  final double networkHealth;

  const KPIPanel({
    super.key,
    required this.totalDevices,
    required this.onlineDevices,
    required this.offlineDevices,
    required this.degradedDevices,
    required this.activeAlerts,
    required this.networkHealth,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF1E293B).withOpacity(0.95)
            : Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF0EA5E9)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.dashboard_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Estado de Red',
                style: TextStyle(
                  color: isDarkMode
                      ? const Color(0xFFF1F5F9)
                      : const Color(0xFF0F172A),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Total Devices
          _buildKPIItem(
            icon: Icons.router_outlined,
            label: 'Dispositivos CPE',
            value: totalDevices.toString(),
            color: const Color(0xFF3B82F6),
            isDarkMode: isDarkMode,
          ),

          const SizedBox(height: 12),

          // Online Devices
          _buildKPIItem(
            icon: Icons.check_circle,
            label: 'En Línea',
            value: onlineDevices.toString(),
            color: const Color(0xFF059669),
            isDarkMode: isDarkMode,
          ),

          const SizedBox(height: 12),

          // Offline Devices
          _buildKPIItem(
            icon: Icons.cancel,
            label: 'Fuera de Línea',
            value: offlineDevices.toString(),
            color: const Color(0xFFDC2626),
            isDarkMode: isDarkMode,
          ),

          const SizedBox(height: 12),

          // Degraded Devices
          _buildKPIItem(
            icon: Icons.warning,
            label: 'Degradados',
            value: degradedDevices.toString(),
            color: const Color(0xFFF59E0B),
            isDarkMode: isDarkMode,
          ),

          const Divider(height: 24),

          // Active Alerts
          _buildKPIItem(
            icon: Icons.notifications_active,
            label: 'Alertas Activas',
            value: activeAlerts.toString(),
            color: const Color(0xFFDC2626),
            isDarkMode: isDarkMode,
          ),

          const SizedBox(height: 12),

          // Network Health
          _buildHealthScore(isDarkMode),
        ],
      ),
    );
  }

  Widget _buildKPIItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isDarkMode,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isDarkMode
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: isDarkMode
                      ? const Color(0xFFF1F5F9)
                      : const Color(0xFF0F172A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHealthScore(bool isDarkMode) {
    Color healthColor;
    if (networkHealth >= 90) {
      healthColor = const Color(0xFF059669); // Green
    } else if (networkHealth >= 70) {
      healthColor = const Color(0xFFF59E0B); // Amber
    } else {
      healthColor = const Color(0xFFDC2626); // Red
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Salud de Red',
              style: TextStyle(
                color: isDarkMode
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
                fontSize: 12,
              ),
            ),
            Text(
              '${networkHealth.toStringAsFixed(1)}%',
              style: TextStyle(
                color: healthColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: networkHealth / 100,
            backgroundColor:
                isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            valueColor: AlwaysStoppedAnimation<Color>(healthColor),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
