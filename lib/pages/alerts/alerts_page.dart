import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import '../../helpers/constants.dart';
import 'widgets/alert_card.dart';

/// Alerts Page - Gestión de alertas e incidentes de red
///
/// Features:
/// - KPI cards (Total Alerts, Critical, Warnings, Resolved Today)
/// - Alert cards (list layout)
/// - Filters (severity, type, status)
class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final alertProvider = context.watch<AlertProvider>();
    final deviceWidth = MediaQuery.of(context).size.width;
    final isMobile = deviceWidth < mobileSize;

    // Filtered alerts
    final alerts = alertProvider.filteredAlerts;

    // KPIs
    final totalAlerts = alertProvider.totalAlerts;
    final criticalAlerts = alertProvider.criticalAlerts;
    final warningAlerts = alertProvider.warningAlerts;
    final resolvedToday = alertProvider.resolvedToday;

    return Container(
      color: theme.background,
      width: double.infinity,
      height: double.infinity,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Alertas e Incidentes',
              style: TextStyle(
                fontSize: isMobile ? 24 : 28,
                fontWeight: FontWeight.bold,
                color: theme.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Gestión de alertas de red y resolución de incidentes',
              style: TextStyle(
                fontSize: 14,
                color: theme.textSecondary,
              ),
            ),

            const SizedBox(height: 24),

            // KPI Cards
            isMobile
                ? Column(
                    children: [
                      _buildKpiCard(
                        theme: theme,
                        icon: Icons.notifications_active,
                        label: 'Total Alertas',
                        value: totalAlerts.toString(),
                        color: theme.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildKpiCard(
                        theme: theme,
                        icon: Icons.error,
                        label: 'Críticas',
                        value: criticalAlerts.toString(),
                        color: theme.error,
                      ),
                      const SizedBox(height: 12),
                      _buildKpiCard(
                        theme: theme,
                        icon: Icons.warning_amber,
                        label: 'Advertencias',
                        value: warningAlerts.toString(),
                        color: theme.warning,
                      ),
                      const SizedBox(height: 12),
                      _buildKpiCard(
                        theme: theme,
                        icon: Icons.check_circle,
                        label: 'Resueltas Hoy',
                        value: resolvedToday.toString(),
                        color: theme.success,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          theme: theme,
                          icon: Icons.notifications_active,
                          label: 'Total Alertas',
                          value: totalAlerts.toString(),
                          color: theme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme: theme,
                          icon: Icons.error,
                          label: 'Críticas',
                          value: criticalAlerts.toString(),
                          color: theme.error,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme: theme,
                          icon: Icons.warning_amber,
                          label: 'Advertencias',
                          value: warningAlerts.toString(),
                          color: theme.warning,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme: theme,
                          icon: Icons.check_circle,
                          label: 'Resueltas Hoy',
                          value: resolvedToday.toString(),
                          color: theme.success,
                        ),
                      ),
                    ],
                  ),

            const SizedBox(height: 24),

            // Filters
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // Severity Filter
                Container(
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.border),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DropdownButton<String>(
                    value: alertProvider.severityFilter,
                    hint: const Text('Severidad'),
                    underline: const SizedBox(),
                    borderRadius: BorderRadius.circular(8),
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('Todas'),
                      ),
                      const DropdownMenuItem(
                        value: 'critical',
                        child: Text('Crítica'),
                      ),
                      const DropdownMenuItem(
                        value: 'warning',
                        child: Text('Advertencia'),
                      ),
                      const DropdownMenuItem(
                        value: 'info',
                        child: Text('Información'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        alertProvider.setSeverityFilter(value);
                      }
                    },
                  ),
                ),

                // Type Filter
                Container(
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.border),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DropdownButton<String>(
                    value: alertProvider.typeFilter,
                    hint: const Text('Tipo'),
                    underline: const SizedBox(),
                    borderRadius: BorderRadius.circular(8),
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('Todos'),
                      ),
                      const DropdownMenuItem(
                        value: 'offline',
                        child: Text('Offline'),
                      ),
                      const DropdownMenuItem(
                        value: 'high_latency',
                        child: Text('Alta Latencia'),
                      ),
                      const DropdownMenuItem(
                        value: 'bandwidth_exceeded',
                        child: Text('BW Excedido'),
                      ),
                      const DropdownMenuItem(
                        value: 'firmware_update',
                        child: Text('Actualización FW'),
                      ),
                      const DropdownMenuItem(
                        value: 'security',
                        child: Text('Seguridad'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        alertProvider.setTypeFilter(value);
                      }
                    },
                  ),
                ),

                // Status Filter
                Container(
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.border),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DropdownButton<String>(
                    value: alertProvider.statusFilter,
                    hint: const Text('Estado'),
                    underline: const SizedBox(),
                    borderRadius: BorderRadius.circular(8),
                    items: [
                      const DropdownMenuItem(
                        value: 'all',
                        child: Text('Todos'),
                      ),
                      const DropdownMenuItem(
                        value: 'active',
                        child: Text('Activas'),
                      ),
                      const DropdownMenuItem(
                        value: 'resolved',
                        child: Text('Resueltas'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        alertProvider.setStatusFilter(value);
                      }
                    },
                  ),
                ),

                // Clear Filters Button
                if (alertProvider.severityFilter != 'all' ||
                    alertProvider.typeFilter != 'all' ||
                    alertProvider.statusFilter != 'all')
                  OutlinedButton.icon(
                    onPressed: () {
                      alertProvider.clearFilters();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.error,
                      side: BorderSide(color: theme.error),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.clear_all, size: 18),
                    label: const Text('Limpiar Filtros'),
                  ),
              ],
            ),

            const SizedBox(height: 24),

            // Alerts
            alerts.isEmpty
                ? Center(
                    child: Container(
                      padding: const EdgeInsets.all(48),
                      child: Column(
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: 80,
                            color: theme.textSecondary.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No hay alertas',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: theme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            alertProvider.severityFilter != 'all' ||
                                    alertProvider.typeFilter != 'all' ||
                                    alertProvider.statusFilter != 'all'
                                ? 'Intenta ajustar los filtros'
                                : 'No hay alertas en este momento',
                            style: TextStyle(
                              fontSize: 14,
                              color: theme.textSecondary.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: alerts
                        .map<Widget>((alert) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: AlertCard(alert: alert),
                            ))
                        .toList(),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required AppTheme theme,
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
