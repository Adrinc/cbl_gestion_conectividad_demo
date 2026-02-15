import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uyfi_network_intelligence/models/models.dart';
import 'package:uyfi_network_intelligence/providers/providers.dart';
import 'package:uyfi_network_intelligence/theme/theme.dart';
import 'package:uyfi_network_intelligence/widgets/widgets.dart';
import 'package:uyfi_network_intelligence/pages/devices/widgets/device_form.dart';

class DeviceMobileCard extends StatelessWidget {
  final Device device;

  const DeviceMobileCard({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<AppTheme>()!;
    final locationProvider = context.watch<LocationProvider>();
    final subscriberProvider = context.watch<SubscriberProvider>();

    final location = locationProvider.getLocationById(device.locationId);
    final subscriber = device.subscriberId != null
        ? subscriberProvider.getSubscriberById(device.subscriberId!)
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.border, width: 1),
      ),
      child: InkWell(
        onTap: () => _showDeviceDetails(context, device),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Serial + Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          _getDeviceIcon(device.model),
                          color: theme.primary,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            device.serial,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: theme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedStatusBadge(status: device.status, compact: true),
                ],
              ),
              const SizedBox(height: 12),

              // Model
              _buildInfoRow(
                icon: Icons.router,
                label: 'Modelo',
                value: device.model,
                theme: theme,
              ),
              const SizedBox(height: 8),

              // Location
              _buildInfoRow(
                icon: Icons.location_on,
                label: 'Ubicación',
                value: location?.name ?? 'Desconocida',
                theme: theme,
              ),
              const SizedBox(height: 8),

              // Subscriber
              _buildInfoRow(
                icon: Icons.person,
                label: 'Suscriptor',
                value: subscriber?.name ?? 'Sin asignar',
                theme: theme,
              ),
              const SizedBox(height: 8),

              // Latency
              _buildInfoRow(
                icon: Icons.speed,
                label: 'Latencia',
                value: '${device.latency.toStringAsFixed(0)} ms',
                valueColor: _getLatencyColor(device.latency),
                theme: theme,
              ),
              const SizedBox(height: 8),

              // Uptime
              _buildInfoRow(
                icon: Icons.timer,
                label: 'Uptime',
                value: _formatUptime(device.uptimeSeconds),
                theme: theme,
              ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: () => _handleEdit(context, device),
                    icon: const Icon(Icons.edit_outlined),
                    color: theme.primary,
                    tooltip: 'Editar',
                  ),
                  IconButton(
                    onPressed: () => _handleReboot(context, device),
                    icon: const Icon(Icons.refresh),
                    color: theme.secondary,
                    tooltip: 'Reiniciar',
                  ),
                  IconButton(
                    onPressed: () => _handleSuspend(context, device),
                    icon: Icon(device.status == 'suspended'
                        ? Icons.play_arrow
                        : Icons.block),
                    color: device.status == 'suspended'
                        ? theme.success
                        : theme.neutral,
                    tooltip: device.status == 'suspended'
                        ? 'Reactivar'
                        : 'Suspender',
                  ),
                  IconButton(
                    onPressed: () => _handleDelete(context, device),
                    icon: const Icon(Icons.delete_outlined),
                    color: theme.error,
                    tooltip: 'Eliminar',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    required AppTheme theme,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 14,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? theme.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  IconData _getDeviceIcon(String model) {
    final modelLower = model.toLowerCase();
    if (modelLower.contains('modem')) {
      return Icons.router;
    } else if (modelLower.contains('router')) {
      return Icons.settings_input_antenna;
    } else if (modelLower.contains('gateway')) {
      return Icons.hub;
    } else {
      return Icons.devices;
    }
  }

  Color _getLatencyColor(double latency) {
    if (latency < 20) {
      return const Color(0xFF059669); // Green
    } else if (latency < 50) {
      return const Color(0xFFF59E0B); // Amber
    } else {
      return const Color(0xFFDC2626); // Red
    }
  }

  String _formatUptime(int seconds) {
    final duration = Duration(seconds: seconds);
    final days = duration.inDays;
    final hours = duration.inHours % 24;

    if (days > 0) {
      return '$days día${days > 1 ? 's' : ''} $hours h';
    } else {
      return '$hours h ${duration.inMinutes % 60} min';
    }
  }

  void _showDeviceDetails(BuildContext context, Device device) {
    final theme = Theme.of(context).extension<AppTheme>()!;
    final locationProvider = context.read<LocationProvider>();
    final subscriberProvider = context.read<SubscriberProvider>();

    final location = locationProvider.getLocationById(device.locationId);
    final subscriber = device.subscriberId != null
        ? subscriberProvider.getSubscriberById(device.subscriberId!)
        : null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(_getDeviceIcon(device.model), color: theme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                device.serial,
                style: TextStyle(color: theme.textPrimary),
              ),
            ),
            AnimatedStatusBadge(status: device.status),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('MAC', device.mac, theme),
              _buildDetailRow('Modelo', device.model, theme),
              _buildDetailRow(
                  'Tipo',
                  device.type == 'residential' ? 'Residencial' : 'Empresarial',
                  theme),
              _buildDetailRow('Firmware', device.firmware, theme),
              _buildDetailRow(
                  'Ubicación', location?.name ?? 'Desconocida', theme),
              _buildDetailRow(
                  'Suscriptor', subscriber?.name ?? 'Sin asignar', theme),
              _buildDetailRow('IP', device.ipAddress ?? 'N/A', theme),
              _buildDetailRow(
                  'Latencia', '${device.latency.toStringAsFixed(0)} ms', theme),
              _buildDetailRow('Descarga',
                  '${device.downloadSpeed.toStringAsFixed(0)} Mbps', theme),
              _buildDetailRow('Subida',
                  '${device.uploadSpeed.toStringAsFixed(0)} Mbps', theme),
              _buildDetailRow('Pérdida de paquetes',
                  '${(device.packetLoss * 100).toStringAsFixed(2)}%', theme),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cerrar', style: TextStyle(color: theme.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: theme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleEdit(BuildContext context, Device device) {
    showDialog(
      context: context,
      builder: (context) => DeviceFormDialog(device: device),
    );
  }

  Future<void> _handleReboot(BuildContext context, Device device) async {
    final deviceProvider = context.read<DeviceProvider>();
    await deviceProvider.rebootDevice(device.id);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Dispositivo ${device.serial} reiniciándose...'),
          backgroundColor: const Color(0xFF0EA5E9),
        ),
      );
    }
  }

  Future<void> _handleSuspend(BuildContext context, Device device) async {
    final deviceProvider = context.read<DeviceProvider>();

    if (device.status == 'suspended') {
      await deviceProvider.reactivateDevice(device.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dispositivo ${device.serial} reactivado'),
            backgroundColor: const Color(0xFF059669),
          ),
        );
      }
    } else {
      await deviceProvider.suspendDevice(device.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dispositivo ${device.serial} suspendido'),
            backgroundColor: const Color(0xFF64748B),
          ),
        );
      }
    }
  }

  Future<void> _handleDelete(BuildContext context, Device device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context).extension<AppTheme>()!;
        return AlertDialog(
          backgroundColor: theme.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Row(
            children: [
              Icon(Icons.warning_amber, color: theme.error),
              const SizedBox(width: 12),
              Text('Confirmar eliminación',
                  style: TextStyle(color: theme.textPrimary)),
            ],
          ),
          content: Text(
            '¿Estás seguro de que deseas eliminar el dispositivo ${device.serial}? Esta acción no se puede deshacer.',
            style: TextStyle(color: theme.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancelar',
                  style: TextStyle(color: theme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      final deviceProvider = context.read<DeviceProvider>();
      await deviceProvider.deleteDevice(device.id);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dispositivo ${device.serial} eliminado'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    }
  }
}
