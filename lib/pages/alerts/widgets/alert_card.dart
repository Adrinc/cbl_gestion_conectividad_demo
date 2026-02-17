import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';
import '../../../functions/date_time_format.dart' as dtf;

/// AlertCard - Card que muestra información de una alerta
///
/// Displays:
/// - Severity indicator (icon + color)
/// - Alert type badge
/// - Device serial
/// - Location name
/// - Message
/// - Timestamp
/// - Status badge (Active/Resolved)
/// - Actions (Resolve, View Details)
class AlertCard extends StatelessWidget {
  final Alert alert;

  const AlertCard({
    super.key,
    required this.alert,
  });

  IconData _getTypeIcon() {
    switch (alert.type.toLowerCase()) {
      case 'offline':
        return Icons.warning_amber_rounded;
      case 'high_latency':
        return Icons.access_time;
      case 'bandwidth_exceeded':
        return Icons.trending_up;
      case 'firmware_update':
        return Icons.system_update;
      case 'security':
        return Icons.security;
      default:
        return Icons.info_outline;
    }
  }

  Color _getSeverityColor(AppTheme theme) {
    switch (alert.severity.toLowerCase()) {
      case 'critical':
        return theme.error;
      case 'warning':
        return theme.warning;
      case 'info':
        return theme.secondary;
      default:
        return theme.neutral;
    }
  }

  IconData _getSeverityIcon() {
    switch (alert.severity.toLowerCase()) {
      case 'critical':
        return Icons.error;
      case 'warning':
        return Icons.warning_amber;
      case 'info':
        return Icons.info;
      default:
        return Icons.help_outline;
    }
  }

  Future<void> _handleResolve(BuildContext context) async {
    final alertProvider = Provider.of<AlertProvider>(context, listen: false);

    // Mostrar dialog para notas
    final notesController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        final theme = AppTheme.of(context);

        return AlertDialog(
          backgroundColor: theme.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle_outline, color: theme.success),
              const SizedBox(width: 12),
              const Text('Resolver Alerta'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Agregar notas sobre la resolución:',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLength: 200,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText:
                      'Ejemplo: Reiniciado dispositivo, conexión restaurada',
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
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.success,
                foregroundColor: Colors.white,
              ),
              child: const Text('Resolver'),
            ),
          ],
        );
      },
    );

    if (result == true && context.mounted) {
      try {
        await alertProvider.resolveAlert(
          alert.id,
          resolvedBy: 'Admin',
          notes: notesController.text.trim().isEmpty
              ? null
              : notesController.text.trim(),
        );

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Alerta resuelta exitosamente'),
              backgroundColor: Color(0xFF059669),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: const Color(0xFFDC2626),
            ),
          );
        }
      }
    }

    notesController.dispose();
  }

  void _handleViewDetails(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = Provider.of<DeviceProvider>(context, listen: false);
    final locationProvider =
        Provider.of<LocationProvider>(context, listen: false);

    // Buscar device y location
    final device = deviceProvider.devices.firstWhere(
      (d) => d.id == alert.deviceId,
      orElse: () => Device(
        id: '',
        serial: 'Desconocido',
        mac: '',
        model: '',
        type: '',
        firmware: '',
        locationId: '',
        status: '',
        latitude: 0,
        longitude: 0,
        uptimeSeconds: 0,
        signalStrength: 0,
        latency: 0,
        downloadSpeed: 0,
        uploadSpeed: 0,
        packetLoss: 0,
        bandwidthLimit: 0,
      ),
    );

    final location = locationProvider.locations.firstWhere(
      (loc) => loc.id == device.locationId,
      orElse: () => Location(
        id: '',
        name: 'Desconocida',
        country: '',
        latitude: 0,
        longitude: 0,
        deviceCount: 0,
        activeCount: 0,
        offlineCount: 0,
        timezone: '',
      ),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            Icon(
              _getSeverityIcon(),
              color: _getSeverityColor(theme),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Detalles de Alerta')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Severity + Type + Status (Wrap evita overflow en móvil)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getSeverityColor(theme).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _getSeverityColor(theme),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getSeverityIcon(),
                          size: 14,
                          color: _getSeverityColor(theme),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          alert.severityLabel,
                          style: TextStyle(
                            color: _getSeverityColor(theme),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.secondary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.secondary),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getTypeIcon(),
                          size: 14,
                          color: theme.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          alert.typeLabel,
                          style: TextStyle(
                            color: theme.secondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badge de estado (Activa/Resuelta)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: alert.resolved
                          ? theme.success.withOpacity(0.15)
                          : theme.error.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: alert.resolved ? theme.success : theme.error,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          alert.resolved ? Icons.check_circle : Icons.cancel,
                          size: 14,
                          color: alert.resolved ? theme.success : theme.error,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          alert.resolved ? 'Resuelta' : 'Activa',
                          style: TextStyle(
                            color: alert.resolved ? theme.success : theme.error,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              // Message
              _buildDetailRow(
                theme: theme,
                icon: Icons.message,
                label: 'Mensaje',
                value: alert.message,
              ),

              const SizedBox(height: 12),

              // Device
              _buildDetailRow(
                theme: theme,
                icon: Icons.router,
                label: 'Dispositivo',
                value: device.serial,
              ),

              const SizedBox(height: 12),

              // Location
              _buildDetailRow(
                theme: theme,
                icon: Icons.location_on,
                label: 'Ubicación',
                value: location.name,
              ),

              const SizedBox(height: 12),

              // Timestamp
              _buildDetailRow(
                theme: theme,
                icon: Icons.access_time,
                label: 'Fecha',
                value: dtf.dateTimeFormat(alert.timestamp),
              ),

              const SizedBox(height: 12),

              // Status
              _buildDetailRow(
                theme: theme,
                icon: alert.resolved ? Icons.check_circle : Icons.cancel,
                label: 'Estado',
                value: alert.resolved ? 'Resuelta' : 'Activa',
              ),

              if (alert.resolved && alert.resolvedAt != null) ...[
                const SizedBox(height: 12),
                _buildDetailRow(
                  theme: theme,
                  icon: Icons.check_circle_outline,
                  label: 'Resuelta',
                  value: dtf.dateTimeFormat(alert.resolvedAt!),
                ),
              ],

              if (alert.resolved && alert.resolvedBy != null) ...[
                const SizedBox(height: 12),
                _buildDetailRow(
                  theme: theme,
                  icon: Icons.person,
                  label: 'Resuelto por',
                  value: alert.resolvedBy!,
                ),
              ],

              if (alert.notes != null && alert.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildDetailRow(
                  theme: theme,
                  icon: Icons.notes,
                  label: 'Notas',
                  value: alert.notes!,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required AppTheme theme,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: theme.textSecondary),
        const SizedBox(width: 8),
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
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();
    final locationProvider = context.watch<LocationProvider>();

    // Buscar device y location
    final device = deviceProvider.devices.firstWhere(
      (d) => d.id == alert.deviceId,
      orElse: () => Device(
        id: '',
        serial: 'Desconocido',
        mac: '',
        model: '',
        type: '',
        firmware: '',
        locationId: '',
        status: '',
        latitude: 0,
        longitude: 0,
        uptimeSeconds: 0,
        signalStrength: 0,
        latency: 0,
        downloadSpeed: 0,
        uploadSpeed: 0,
        packetLoss: 0,
        bandwidthLimit: 0,
      ),
    );

    final location = locationProvider.locations.firstWhere(
      (loc) => loc.id == device.locationId,
      orElse: () => Location(
        id: '',
        name: 'Desconocida',
        country: '',
        latitude: 0,
        longitude: 0,
        deviceCount: 0,
        activeCount: 0,
        offlineCount: 0,
        timezone: '',
      ),
    );

    final severityColor = _getSeverityColor(theme);

    return Card(
      color: theme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: alert.resolved ? theme.border : severityColor.withOpacity(0.3),
          width: alert.resolved ? 1 : 2,
        ),
      ),
      elevation: alert.resolved ? 1 : 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Severity + Type + Status (Wrap para salto de línea)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // Severity Indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: severityColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: severityColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_getSeverityIcon(), size: 14, color: severityColor),
                      const SizedBox(width: 6),
                      Text(
                        alert.severityLabel,
                        style: TextStyle(
                          color: severityColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // Type Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.secondary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.secondary),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_getTypeIcon(), size: 14, color: theme.secondary),
                      const SizedBox(width: 6),
                      Text(
                        alert.typeLabel,
                        style: TextStyle(
                          color: theme.secondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: alert.resolved
                        ? theme.success.withOpacity(0.15)
                        : theme.error.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: alert.resolved ? theme.success : theme.error,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        alert.resolved ? Icons.check_circle : Icons.cancel,
                        size: 14,
                        color: alert.resolved ? theme.success : theme.error,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        alert.resolved ? 'Resuelta' : 'Activa',
                        style: TextStyle(
                          color: alert.resolved ? theme.success : theme.error,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Message
            Text(
              alert.message,
              style: TextStyle(
                fontSize: 14,
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            // Device + Location + Timestamp (Wrap para evitar overflow en móvil)
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.router, size: 14, color: theme.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        device.serial,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_on,
                        size: 14, color: theme.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        location.name,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time,
                        size: 14, color: theme.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        dtf.dateTimeFormat(alert.timestamp),
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            if (!alert.resolved) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _handleViewDetails(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.primary,
                        side: BorderSide(color: theme.border),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.info_outline, size: 18),
                      label: const Text('Ver Detalles'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleResolve(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Resolver'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // View Details button for resolved
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _handleViewDetails(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.primary,
                    side: BorderSide(color: theme.border),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.info_outline, size: 18),
                  label: const Text('Ver Detalles'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
