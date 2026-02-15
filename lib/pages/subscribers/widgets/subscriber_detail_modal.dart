import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/models.dart';
import '../../../providers/subscriber_provider.dart';
import '../../../providers/device_provider.dart';
import '../../../theme/theme.dart';
import '../../../widgets/status_badge.dart';
import '../../../functions/date_format.dart';
import 'subscriber_form.dart';

/// SubscriberDetailModal - Modal detallado con información completa del suscriptor
///
/// Incluye:
/// - Información personal completa
/// - Lista de devices asignados con quick actions
/// - Botón "Assign Device" para asignar nuevos devices
/// - Quick actions: Suspend/Activate, Change Plan, Edit
class SubscriberDetailModal extends StatefulWidget {
  final Subscriber subscriber;

  const SubscriberDetailModal({
    super.key,
    required this.subscriber,
  });

  @override
  State<SubscriberDetailModal> createState() => _SubscriberDetailModalState();
}

class _SubscriberDetailModalState extends State<SubscriberDetailModal> {
  String? _selectedDeviceId; // Para dropdown "Assign Device"

  void _handleSuspend() async {
    final subscriberProvider = context.read<SubscriberProvider>();

    try {
      if (widget.subscriber.accountStatus == 'suspended') {
        // Reactivate
        await subscriberProvider.updateSubscriber(
          widget.subscriber.id,
          widget.subscriber.copyWith(accountStatus: 'active'),
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Suscriptor reactivado exitosamente'),
            backgroundColor: Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        // Suspend
        await subscriberProvider.updateSubscriber(
          widget.subscriber.id,
          widget.subscriber.copyWith(accountStatus: 'suspended'),
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Suscriptor suspendido exitosamente'),
            backgroundColor: Color(0xFF64748B),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleChangePlan() {
    // Show dialog para cambiar plan (simplificado)
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar Plan de Servicio'),
        content: const Text(
          'En una aplicación real, aquí aparecería un selector de planes con diferentes opciones y precios.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _handleEdit() {
    showDialog(
      context: context,
      builder: (context) => SubscriberFormDialog(subscriber: widget.subscriber),
    );
  }

  void _handleUnassignDevice(String deviceId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desasignar Dispositivo'),
        content: const Text(
            '¿Está seguro de que desea desasignar este dispositivo del suscriptor?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626)),
            child: const Text('Desasignar'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      final subscriberProvider = context.read<SubscriberProvider>();
      final deviceProvider = context.read<DeviceProvider>();

      // Remover device de la lista del subscriber
      final updatedDeviceIds = List<String>.from(widget.subscriber.deviceIds)
        ..remove(deviceId);

      await subscriberProvider.updateSubscriber(
        widget.subscriber.id,
        widget.subscriber.copyWith(deviceIds: updatedDeviceIds),
      );

      // Actualizar device para remover subscriberId
      final device = deviceProvider.devices.firstWhere((d) => d.id == deviceId);
      await deviceProvider.updateDevice(
          deviceId, device.copyWith(subscriberId: null));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dispositivo desasignado exitosamente'),
          backgroundColor: Color(0xFF0EA5E9),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleAssignDevice() async {
    if (_selectedDeviceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleccione un dispositivo para asignar'),
          backgroundColor: Color(0xFFF59E0B),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      final subscriberProvider = context.read<SubscriberProvider>();
      final deviceProvider = context.read<DeviceProvider>();

      // Agregar device a la lista del subscriber
      final updatedDeviceIds = List<String>.from(widget.subscriber.deviceIds)
        ..add(_selectedDeviceId!);

      await subscriberProvider.updateSubscriber(
        widget.subscriber.id,
        widget.subscriber.copyWith(deviceIds: updatedDeviceIds),
      );

      // Actualizar device para asignar subscriberId
      final device =
          deviceProvider.devices.firstWhere((d) => d.id == _selectedDeviceId);
      await deviceProvider.updateDevice(
        _selectedDeviceId!,
        device.copyWith(subscriberId: widget.subscriber.id),
      );

      if (!mounted) return;

      setState(() => _selectedDeviceId = null); // Reset dropdown

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dispositivo asignado exitosamente'),
          backgroundColor: Color(0xFF059669),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildDetailRow(String label, String value,
      {IconData? icon, Widget? trailing}) {
    final theme = AppTheme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: theme.textSecondary),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                trailing ??
                    Text(
                      value,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 14,
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(Device device) {
    final theme = AppTheme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.border),
      ),
      child: Row(
        children: [
          Icon(
            device.model.toLowerCase().contains('modem')
                ? Icons.router
                : device.model.toLowerCase().contains('router')
                    ? Icons.settings_input_antenna
                    : Icons.hub,
            color: theme.primary,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.serial,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  device.model,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          AnimatedStatusBadge(status: device.status, compact: true),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => _handleUnassignDevice(device.id),
            icon: Icon(Icons.link_off, color: theme.error, size: 20),
            tooltip: 'Desasignar',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();
    final subscriberProvider = context.watch<SubscriberProvider>();

    // Obtener subscriber actualizado desde provider
    final currentSubscriber = subscriberProvider.subscribers.firstWhere(
      (s) => s.id == widget.subscriber.id,
      orElse: () => widget.subscriber,
    );

    // Devices asignados a este subscriber
    final assignedDevices = deviceProvider.devices
        .where((d) => currentSubscriber.deviceIds.contains(d.id))
        .toList();

    // Devices disponibles para asignar (sin subscriber asignado)
    final availableDevices = deviceProvider.devices
        .where((d) => d.subscriberId == null || d.subscriberId!.isEmpty)
        .toList();

    // Status badge del account
    Color statusColor;
    String statusLabel;
    switch (currentSubscriber.accountStatus) {
      case 'active':
        statusColor = const Color(0xFF059669);
        statusLabel = 'ACTIVO';
        break;
      case 'suspended':
        statusColor = const Color(0xFF64748B);
        statusLabel = 'SUSPENDIDO';
        break;
      case 'limited':
        statusColor = const Color(0xFFF59E0B);
        statusLabel = 'LIMITADO';
        break;
      default:
        statusColor = const Color(0xFF64748B);
        statusLabel = currentSubscriber.accountStatus.toUpperCase();
    }

    return Dialog(
      backgroundColor: theme.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 700,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentSubscriber.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          currentSubscriber.email,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white70, width: 1),
                    ),
                    child: Text(
                      statusLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Quick Actions
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _handleEdit,
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text('Editar'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: theme.primary,
                              side: BorderSide(color: theme.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _handleSuspend,
                            icon: Icon(
                              currentSubscriber.accountStatus == 'suspended'
                                  ? Icons.check_circle
                                  : Icons.block,
                              size: 18,
                            ),
                            label: Text(
                              currentSubscriber.accountStatus == 'suspended'
                                  ? 'Reactivar'
                                  : 'Suspender',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  currentSubscriber.accountStatus == 'suspended'
                                      ? const Color(0xFF059669)
                                      : const Color(0xFF64748B),
                              side: BorderSide(
                                color: currentSubscriber.accountStatus ==
                                        'suspended'
                                    ? const Color(0xFF059669)
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _handleChangePlan,
                            icon: const Icon(Icons.change_circle, size: 18),
                            label: const Text('Cambiar Plan'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: theme.secondary,
                              side: BorderSide(color: theme.secondary),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Información General
                    Text(
                      'Información General',
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: theme.border),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow('Email', currentSubscriber.email,
                              icon: Icons.email_outlined),
                          if (currentSubscriber.phone != null)
                            _buildDetailRow(
                                'Teléfono', currentSubscriber.phone!,
                                icon: Icons.phone_outlined),
                          _buildDetailRow(
                              'Plan de Servicio', currentSubscriber.servicePlan,
                              icon: Icons.router_outlined),
                          _buildDetailRow(
                            'Límite de Ancho de Banda',
                            '${currentSubscriber.bandwidthLimit} Mbps',
                            icon: Icons.speed_outlined,
                          ),
                          _buildDetailRow(
                            'Fecha de Creación',
                            dateFormat(currentSubscriber.createdAt),
                            icon: Icons.calendar_today_outlined,
                          ),
                          if (currentSubscriber.billingAddress != null)
                            _buildDetailRow(
                              'Dirección',
                              currentSubscriber.billingAddress!,
                              icon: Icons.location_on_outlined,
                            ),
                          if (currentSubscriber.notes != null)
                            _buildDetailRow('Notas', currentSubscriber.notes!,
                                icon: Icons.note_outlined),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Dispositivos Asignados
                    Row(
                      children: [
                        Text(
                          'Dispositivos Asignados',
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${assignedDevices.length}',
                            style: TextStyle(
                              color: theme.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (assignedDevices.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: theme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: theme.border),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.devices_other,
                                  size: 48, color: theme.textDisabled),
                              const SizedBox(height: 12),
                              Text(
                                'No hay dispositivos asignados',
                                style: TextStyle(color: theme.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...assignedDevices
                          .map((device) => _buildDeviceCard(device)),

                    const SizedBox(height: 16),

                    // Asignar Nuevo Dispositivo
                    if (availableDevices.isNotEmpty) ...[
                      Text(
                        'Asignar Nuevo Dispositivo',
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedDeviceId,
                              hint: const Text('Seleccionar dispositivo...'),
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: theme.border),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                              ),
                              items: availableDevices.map((device) {
                                return DropdownMenuItem<String>(
                                  value: device.id,
                                  child: Text(
                                      '${device.serial} - ${device.model}'),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => _selectedDeviceId = value);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: _handleAssignDevice,
                            icon: const Icon(Icons.add_link, size: 18),
                            label: const Text('Asignar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
                            ),
                          ),
                        ],
                      ),
                    ] else
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: const Color(0xFFF59E0B).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: Color(0xFFF59E0B), size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'No hay dispositivos disponibles para asignar',
                                style: TextStyle(
                                  color: theme.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
