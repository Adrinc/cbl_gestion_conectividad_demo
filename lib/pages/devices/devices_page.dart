import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uyfi_network_intelligence/helpers/constants.dart';
import 'package:uyfi_network_intelligence/providers/providers.dart';
import 'package:uyfi_network_intelligence/theme/theme.dart';
import 'package:uyfi_network_intelligence/pages/devices/widgets/device_form.dart';
import 'package:uyfi_network_intelligence/pages/devices/widgets/device_pluto_grid.dart';
import 'package:uyfi_network_intelligence/pages/devices/widgets/device_mobile_card.dart';

class DevicesPage extends StatefulWidget {
  const DevicesPage({super.key});

  @override
  State<DevicesPage> createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage> {
  // Mobile filters
  String _selectedStatusFilter =
      'all'; // all | online | offline | degraded | suspended
  String _selectedTypeFilter = 'all'; // all | residential | business

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();
    final analyticsProvider = context.watch<AnalyticsProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= mobileSize;

    // KPI widgets reutilizables
    final kpiWidgets = [
      _buildCompactKPI(
        title: isMobile ? 'Total' : 'Total Dispositivos',
        value: deviceProvider.totalDevices.toString(),
        icon: Icons.devices,
        color: theme.primary,
        theme: theme,
      ),
      _buildCompactKPI(
        title: 'Online',
        value: deviceProvider.onlineDevices.toString(),
        icon: Icons.check_circle,
        color: theme.success,
        subtitle:
            '${((deviceProvider.onlineDevices / deviceProvider.totalDevices) * 100).toStringAsFixed(1)}%',
        theme: theme,
      ),
      _buildCompactKPI(
        title: 'Offline',
        value: deviceProvider.offlineDevices.toString(),
        icon: Icons.cancel,
        color: theme.error,
        subtitle:
            '${((deviceProvider.offlineDevices / deviceProvider.totalDevices) * 100).toStringAsFixed(1)}%',
        theme: theme,
      ),
      _buildCompactKPI(
        title: isMobile ? 'Health' : 'Health Score',
        value:
            '${(analyticsProvider.currentMetrics?.networkHealthScore ?? 0).toStringAsFixed(1)}%',
        icon: Icons.favorite,
        color: _getHealthColor(
            (analyticsProvider.currentMetrics?.networkHealthScore ?? 0), theme),
        theme: theme,
      ),
    ];

    // En móvil: todo scrolleable (KPIs + contenido)
    // En desktop: KPIs sticky arriba + contenido scrolleable
    if (isMobile) {
      return Scaffold(
        backgroundColor: theme.background,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // KPIs en 2x2 grid para móvil
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: kpiWidgets[0]),
                        const SizedBox(width: 10),
                        Expanded(child: kpiWidgets[1]),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: kpiWidgets[2]),
                        const SizedBox(width: 10),
                        Expanded(child: kpiWidgets[3]),
                      ],
                    ),
                  ],
                ),
              ),

              // Action Bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    // Add Device Button
                    ElevatedButton.icon(
                      onPressed: () => _showAddDeviceDialog(context),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Agregar Dispositivo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Export CSV Button
                    OutlinedButton.icon(
                      onPressed: () => _handleExportCSV(context),
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('Exportar CSV'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 16),
                        side: BorderSide(color: theme.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Mobile Filters
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    // Status Filter
                    Expanded(
                      child: _buildMobileFilterDropdown(
                        label: 'Estado',
                        value: _selectedStatusFilter,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('Todos')),
                          DropdownMenuItem(
                              value: 'online', child: Text('Online')),
                          DropdownMenuItem(
                              value: 'offline', child: Text('Offline')),
                          DropdownMenuItem(
                              value: 'degraded', child: Text('Degradado')),
                          DropdownMenuItem(
                              value: 'suspended', child: Text('Suspendido')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatusFilter = value!;
                          });
                        },
                        theme: theme,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Type Filter
                    Expanded(
                      child: _buildMobileFilterDropdown(
                        label: 'Tipo',
                        value: _selectedTypeFilter,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('Todos')),
                          DropdownMenuItem(
                              value: 'residential', child: Text('Residencial')),
                          DropdownMenuItem(
                              value: 'business', child: Text('Empresarial')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedTypeFilter = value!;
                          });
                        },
                        theme: theme,
                      ),
                    ),
                  ],
                ),
              ),

              // Device List/Grid (sin Expanded en móvil)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: _buildMobileCardList(),
              ),
            ],
          ),
        ),
      );
    }

    // Desktop: KPIs sticky + contenido scrolleable
    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          // KPIs Section - Sticky en desktop
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(
              children: [
                Expanded(child: kpiWidgets[0]),
                const SizedBox(width: 16),
                Expanded(child: kpiWidgets[1]),
                const SizedBox(width: 16),
                Expanded(child: kpiWidgets[2]),
                const SizedBox(width: 16),
                Expanded(child: kpiWidgets[3]),
              ],
            ),
          ),

          // Action Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                // Add Device Button
                ElevatedButton.icon(
                  onPressed: () => _showAddDeviceDialog(context),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Agregar Dispositivo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Export CSV Button
                OutlinedButton.icon(
                  onPressed: () => _handleExportCSV(context),
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Exportar CSV'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.primary,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    side: BorderSide(color: theme.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                const Spacer(),

                // Bulk Actions
                OutlinedButton.icon(
                  onPressed: () => _handleBulkSuspend(context),
                  icon: const Icon(Icons.block, size: 18),
                  label: const Text('Suspender Seleccionados'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.neutral,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    side: BorderSide(color: theme.neutral),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => _handleBulkReboot(context),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Reiniciar Seleccionados'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.secondary,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    side: BorderSide(color: theme.secondary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Device Grid (PlutoGrid)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: const DevicePlutoGrid(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileCardList() {
    final deviceProvider = context.watch<DeviceProvider>();

    // Apply filters
    var filteredDevices = deviceProvider.devices;

    if (_selectedStatusFilter != 'all') {
      filteredDevices = filteredDevices
          .where(
              (device) => device.status.toLowerCase() == _selectedStatusFilter)
          .toList();
    }

    if (_selectedTypeFilter != 'all') {
      filteredDevices = filteredDevices
          .where((device) => device.type == _selectedTypeFilter)
          .toList();
    }

    if (filteredDevices.isEmpty) {
      final theme = AppTheme.of(context);
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.devices_other,
              size: 64,
              color: theme.textDisabled,
            ),
            const SizedBox(height: 16),
            Text(
              'No hay dispositivos que mostrar',
              style: TextStyle(
                fontSize: 16,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: filteredDevices.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DeviceMobileCard(device: filteredDevices[index]),
        );
      },
    );
  }

  Widget _buildMobileFilterDropdown({
    required String label,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
    required AppTheme theme,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.primary, width: 2),
        ),
        filled: true,
        fillColor: theme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      isDense: true,
    );
  }

  Color _getHealthColor(double health, AppTheme theme) {
    if (health >= 90) {
      return theme.success;
    } else if (health >= 70) {
      return theme.warning;
    } else {
      return theme.error;
    }
  }

  void _showAddDeviceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const DeviceFormDialog(),
    );
  }

  void _handleExportCSV(BuildContext context) {
    final theme = AppTheme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: theme.primary),
            const SizedBox(width: 12),
            Text('Exportar CSV', style: TextStyle(color: theme.textPrimary)),
          ],
        ),
        content: Text(
          'En una aplicación real, esta función exportaría todos los dispositivos a un archivo CSV.\n\nEsta es una demostración sin backend, por lo que la exportación está simulada.',
          style: TextStyle(color: theme.textSecondary),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _handleBulkSuspend(BuildContext context) {
    final theme = AppTheme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: theme.primary),
            const SizedBox(width: 12),
            Text('Suspender Seleccionados',
                style: TextStyle(color: theme.textPrimary)),
          ],
        ),
        content: Text(
          'Para usar esta función:\n\n1. Selecciona dispositivos haciendo clic en sus checkboxes en la tabla\n2. Haz clic en este botón para suspenderlos todos a la vez\n\nPor ahora, puedes suspender dispositivos individualmente haciendo clic en el botón de suspender en cada fila.',
          style: TextStyle(color: theme.textSecondary),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _handleBulkReboot(BuildContext context) {
    final theme = AppTheme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: theme.primary),
            const SizedBox(width: 12),
            Text('Reiniciar Seleccionados',
                style: TextStyle(color: theme.textPrimary)),
          ],
        ),
        content: Text(
          'Para usar esta función:\n\n1. Selecciona dispositivos haciendo clic en sus checkboxes en la tabla\n2. Haz clic en este botón para reiniciarlos todos a la vez\n\nPor ahora, puedes reiniciar dispositivos individualmente haciendo clic en el botón de reiniciar en cada fila.',
          style: TextStyle(color: theme.textSecondary),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Entendido'),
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
          // Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          // Content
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
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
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
