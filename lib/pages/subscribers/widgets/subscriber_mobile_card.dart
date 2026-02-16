import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/models.dart';
import '../../../providers/subscriber_provider.dart';
import '../../../providers/device_provider.dart';
import '../../../theme/theme.dart';
import 'subscriber_form.dart';
import 'subscriber_detail_modal.dart';

/// SubscriberMobileCard - Card responsive para vista mobile de suscriptores
///
/// Muestra:
/// - Nombre y email
/// - Plan de servicio (badge)
/// - Cantidad de devices asignados
/// - Estado de cuenta (badge)
/// - Botones de acción: View details, Edit, Delete
class SubscriberMobileCard extends StatelessWidget {
  final Subscriber subscriber;

  const SubscriberMobileCard({
    super.key,
    required this.subscriber,
  });

  void _handleViewDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => SubscriberDetailModal(subscriber: subscriber),
    );
  }

  void _handleEdit(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => SubscriberFormDialog(subscriber: subscriber),
    );
  }

  void _handleDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Suscriptor'),
        content: Text(
          '¿Está seguro de que desea eliminar a ${subscriber.name}?\n\n'
          'Esta acción no se puede deshacer. Los dispositivos asignados quedarán sin suscriptor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626)),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      await context.read<SubscriberProvider>().deleteSubscriber(subscriber.id);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Suscriptor ${subscriber.name} eliminado exitosamente'),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildInfoRow(
      IconData icon, String label, String value, AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.textSecondary),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF059669);
      case 'suspended':
        return const Color(0xFF64748B);
      case 'limited':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF64748B);
    }
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return 'ACTIVO';
      case 'suspended':
        return 'SUSPENDIDO';
      case 'limited':
        return 'LIMITADO';
      default:
        return status.toUpperCase();
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Icons.check_circle;
      case 'suspended':
        return Icons.block;
      case 'limited':
        return Icons.warning;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();

    // Contar devices asignados
    final assignedDevices = deviceProvider.devices
        .where((d) => subscriber.deviceIds.contains(d.id))
        .toList();

    final statusColor = _getStatusColor(subscriber.accountStatus);
    final statusLabel = _getStatusLabel(subscriber.accountStatus);
    final statusIcon = _getStatusIcon(subscriber.accountStatus);

    final isBusiness =
        subscriber.servicePlan.toLowerCase().contains('empresarial');

    return Card(
      color: theme.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.border),
      ),
      child: InkWell(
        onTap: () => _handleViewDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Nombre + Estado
              Row(
                children: [
                  Icon(Icons.person, color: theme.primary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subscriber.name,
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subscriber.email,
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 12, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Plan de Servicio
              Row(
                children: [
                  Icon(Icons.router_outlined,
                      size: 16, color: theme.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'Plan:',
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isBusiness
                            ? theme.accent.withOpacity(0.15)
                            : theme.secondary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        subscriber.servicePlan,
                        style: TextStyle(
                          color: isBusiness ? theme.accent : theme.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Límite de Ancho de Banda
              _buildInfoRow(
                Icons.speed_outlined,
                'Límite BW',
                '${subscriber.bandwidthLimit} Mbps',
                theme,
              ),

              // Cantidad de Devices
              Row(
                children: [
                  Icon(Icons.devices_other,
                      size: 16, color: theme.textSecondary),
                  const SizedBox(width: 8),
                  Text(
                    'Dispositivos:',
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: assignedDevices.isNotEmpty
                          ? theme.primary.withOpacity(0.1)
                          : theme.neutral.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${assignedDevices.length}',
                      style: TextStyle(
                        color: assignedDevices.isNotEmpty
                            ? theme.primary
                            : theme.neutral,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // View Details
                  OutlinedButton.icon(
                    onPressed: () => _handleViewDetails(context),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('Ver'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.primary,
                      side: BorderSide(color: theme.primary),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Edit
                  IconButton(
                    onPressed: () => _handleEdit(context),
                    icon: Icon(Icons.edit, color: theme.primary, size: 20),
                    tooltip: 'Editar',
                  ),
                  // Delete
                  IconButton(
                    onPressed: () => _handleDelete(context),
                    icon: Icon(Icons.delete, color: theme.error, size: 20),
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
}
