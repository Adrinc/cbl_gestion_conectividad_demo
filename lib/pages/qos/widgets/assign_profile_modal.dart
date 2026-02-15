import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';

/// AssignProfileModal - Modal para asignar perfil QoS a múltiples dispositivos
///
/// Muestra lista de dispositivos con checkboxes:
/// - Checked: dispositivos con profile.id
/// - Unchecked: dispositivos sin profile o con otro profile
///
/// Al guardar:
/// - Checked devices → device.qosProfileId = profile.id
/// - Unchecked devices (que tenían este profile) → device.qosProfileId = null
class AssignProfileModal extends StatefulWidget {
  final QoSProfile profile;

  const AssignProfileModal({
    super.key,
    required this.profile,
  });

  @override
  State<AssignProfileModal> createState() => _AssignProfileModalState();
}

class _AssignProfileModalState extends State<AssignProfileModal> {
  final Set<String> _selectedDeviceIds = {};
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Pre-seleccionar dispositivos que ya tienen este profile
    final deviceProvider = Provider.of<DeviceProvider>(context, listen: false);
    for (var device in deviceProvider.devices) {
      if (device.qosProfileId == widget.profile.id) {
        _selectedDeviceIds.add(device.id);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final deviceProvider = Provider.of<DeviceProvider>(context, listen: false);

    try {
      // Para cada dispositivo seleccionado, asignar el profile
      for (var deviceId in _selectedDeviceIds) {
        final device =
            deviceProvider.devices.firstWhere((d) => d.id == deviceId);
        final updatedDevice = device.copyWith(qosProfileId: widget.profile.id);
        await deviceProvider.updateDevice(deviceId, updatedDevice);
      }

      // Para dispositivos NO seleccionados que TENÍAN este profile, remover
      for (var device in deviceProvider.devices) {
        if (device.qosProfileId == widget.profile.id &&
            !_selectedDeviceIds.contains(device.id)) {
          final updatedDevice = device.copyWith(qosProfileId: null);
          await deviceProvider.updateDevice(device.id, updatedDevice);
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Perfil asignado a ${_selectedDeviceIds.length} dispositivo(s)',
            ),
            backgroundColor: const Color(0xFF059669),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    }
  }

  List<Device> _getFilteredDevices(List<Device> devices) {
    if (_searchQuery.isEmpty) return devices;

    return devices.where((device) {
      final query = _searchQuery.toLowerCase();
      return device.serial.toLowerCase().contains(query) ||
          device.model.toLowerCase().contains(query) ||
          device.locationId.toLowerCase().contains(query);
    }).toList();
  }

  Widget _buildDeviceItem(Device device, LocationProvider locationProvider) {
    final theme = AppTheme.of(context);
    final isSelected = _selectedDeviceIds.contains(device.id);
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

    // Status color
    Color statusColor;
    IconData statusIcon;
    switch (device.status.toLowerCase()) {
      case 'online':
        statusColor = theme.success;
        statusIcon = Icons.check_circle;
        break;
      case 'offline':
        statusColor = theme.error;
        statusIcon = Icons.cancel;
        break;
      case 'degraded':
        statusColor = theme.warning;
        statusIcon = Icons.warning;
        break;
      default:
        statusColor = theme.neutral;
        statusIcon = Icons.help_outline;
    }

    return InkWell(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedDeviceIds.remove(device.id);
          } else {
            _selectedDeviceIds.add(device.id);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.primary.withOpacity(0.1) : theme.surface,
          border: Border.all(
            color: isSelected ? theme.primary : theme.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            // Checkbox
            Checkbox(
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selectedDeviceIds.add(device.id);
                  } else {
                    _selectedDeviceIds.remove(device.id);
                  }
                });
              },
              activeColor: theme.primary,
            ),

            const SizedBox(width: 12),

            // Device info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Serial + Status
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          device.serial,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: theme.textPrimary,
                          ),
                        ),
                      ),
                      Icon(statusIcon, size: 16, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        device.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Model + Location
                  Row(
                    children: [
                      Icon(Icons.router, size: 14, color: theme.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        device.model,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.location_on,
                          size: 14, color: theme.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final filteredDevices = _getFilteredDevices(deviceProvider.devices);

    return Dialog(
      backgroundColor: theme.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.assignment_turned_in,
                  color: theme.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Asignar Perfil a Dispositivos',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: theme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.profile.name,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: theme.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Search
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por serial, modelo o ubicación...',
                prefixIcon: Icon(Icons.search, color: theme.primary),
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
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),

            const SizedBox(height: 16),

            // Selected count
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.primary),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: theme.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${_selectedDeviceIds.length} dispositivo(s) seleccionado(s)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Device list
            Expanded(
              child: filteredDevices.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: theme.textSecondary.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No se encontraron dispositivos',
                            style: TextStyle(
                              fontSize: 16,
                              color: theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredDevices.length,
                      itemBuilder: (context, index) {
                        return _buildDeviceItem(
                          filteredDevices[index],
                          locationProvider,
                        );
                      },
                    ),
            ),

            const SizedBox(height: 24),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.textSecondary,
                      side: BorderSide(color: theme.border),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _selectedDeviceIds.isEmpty ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Asignar Seleccionados'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
