import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uyfi_network_intelligence/models/models.dart';
import 'package:uyfi_network_intelligence/providers/providers.dart';
import 'package:uyfi_network_intelligence/theme/theme.dart';

class DeviceFormDialog extends StatefulWidget {
  final Device? device; // null = Add mode, not null = Edit mode

  const DeviceFormDialog({super.key, this.device});

  @override
  State<DeviceFormDialog> createState() => _DeviceFormDialogState();
}

class _DeviceFormDialogState extends State<DeviceFormDialog> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _serialController;
  late TextEditingController _macController;
  late TextEditingController _modelController;
  late TextEditingController _firmwareController;
  late TextEditingController _ipController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _signalStrengthController;
  late TextEditingController _bandwidthLimitController;

  // Dropdowns
  String _selectedType = 'residential'; // residential | business
  String? _selectedLocationId;
  String? _selectedSubscriberId;
  String _selectedStatus = 'online';

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with existing device data (if edit mode)
    _serialController =
        TextEditingController(text: widget.device?.serial ?? '');
    _macController = TextEditingController(text: widget.device?.mac ?? '');
    _modelController = TextEditingController(text: widget.device?.model ?? '');
    _firmwareController =
        TextEditingController(text: widget.device?.firmware ?? '');
    _ipController = TextEditingController(text: widget.device?.ipAddress ?? '');
    _latitudeController =
        TextEditingController(text: widget.device?.latitude.toString() ?? '');
    _longitudeController =
        TextEditingController(text: widget.device?.longitude.toString() ?? '');
    _signalStrengthController = TextEditingController(
        text: widget.device?.signalStrength.toString() ?? '-65');
    _bandwidthLimitController = TextEditingController(
        text: widget.device?.bandwidthLimit.toString() ?? '0');

    if (widget.device != null) {
      _selectedType = widget.device!.type;
      _selectedLocationId = widget.device!.locationId;
      _selectedSubscriberId = widget.device!.subscriberId;
      _selectedStatus = widget.device!.status;
    }
  }

  @override
  void dispose() {
    _serialController.dispose();
    _macController.dispose();
    _modelController.dispose();
    _firmwareController.dispose();
    _ipController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _signalStrengthController.dispose();
    _bandwidthLimitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final locationProvider = context.watch<LocationProvider>();
    final subscriberProvider = context.watch<SubscriberProvider>();

    return Dialog(
      backgroundColor: theme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.primary,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  Icon(
                    widget.device == null
                        ? Icons.add_circle_outline
                        : Icons.edit_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.device == null
                        ? 'Agregar Dispositivo'
                        : 'Editar Dispositivo',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Serial
                      _buildTextField(
                        controller: _serialController,
                        label: 'Serial *',
                        hint: 'CPE-MEX-001',
                        icon: Icons.numbers,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Serial requerido';
                          }
                          return null;
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),

                      // MAC Address
                      _buildTextField(
                        controller: _macController,
                        label: 'Dirección MAC *',
                        hint: '00:1A:2B:3C:4D:5E',
                        icon: Icons.badge_outlined,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'MAC requerida';
                          }
                          return null;
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),

                      // Model
                      _buildTextField(
                        controller: _modelController,
                        label: 'Modelo *',
                        hint: 'Router Wifi 6',
                        icon: Icons.router,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Modelo requerido';
                          }
                          return null;
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),

                      // Type Dropdown
                      _buildDropdown<String>(
                        label: 'Tipo *',
                        value: _selectedType,
                        prefixIcon: Icons.category,
                        items: [
                          DropdownMenuItem(
                            value: 'residential',
                            child: Row(
                              children: [
                                Icon(Icons.home,
                                    size: 18, color: theme.primary),
                                const SizedBox(width: 12),
                                const Text('Residencial'),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'business',
                            child: Row(
                              children: [
                                Icon(Icons.business,
                                    size: 18, color: theme.primary),
                                const SizedBox(width: 12),
                                const Text('Empresarial'),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value!;
                          });
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),

                      // Firmware
                      _buildTextField(
                        controller: _firmwareController,
                        label: 'Firmware',
                        hint: 'v2.4.1',
                        icon: Icons.system_update_alt,
                        theme: theme,
                      ),
                      const SizedBox(height: 16),

                      // Location Dropdown
                      _buildDropdown<String>(
                        label: 'Ubicación *',
                        value: _selectedLocationId,
                        hint: 'Seleccionar ubicación',
                        prefixIcon: Icons.location_on,
                        items: locationProvider.locations.map((location) {
                          return DropdownMenuItem(
                            value: location.id,
                            child: Row(
                              children: [
                                Icon(Icons.location_city,
                                    size: 18, color: theme.secondary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    location.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedLocationId = value;
                            // Auto-set coordinates based on location
                            final location =
                                locationProvider.getLocationById(value!);
                            if (location != null) {
                              _latitudeController.text =
                                  location.latitude.toString();
                              _longitudeController.text =
                                  location.longitude.toString();
                            }
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ubicación requerida';
                          }
                          return null;
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),

                      // Subscriber Dropdown (Optional)
                      _buildDropdown<String?>(
                        label: 'Suscriptor (Opcional)',
                        value: _selectedSubscriberId,
                        hint: 'Sin asignar',
                        prefixIcon: Icons.person,
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Row(
                              children: [
                                Icon(Icons.person_off_outlined,
                                    size: 18, color: theme.neutral),
                                const SizedBox(width: 12),
                                const Text('Sin asignar'),
                              ],
                            ),
                          ),
                          ...subscriberProvider.subscribers.map((subscriber) {
                            return DropdownMenuItem<String?>(
                              value: subscriber.id,
                              child: Row(
                                children: [
                                  Icon(Icons.person,
                                      size: 18, color: theme.success),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          subscriber.name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: theme.textPrimary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          subscriber.email,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: theme.textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedSubscriberId = value;
                          });
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),

                      // Status Dropdown (only in Edit mode)
                      if (widget.device != null) ...[
                        _buildDropdown<String>(
                          label: 'Estado',
                          value: _selectedStatus,
                          prefixIcon: Icons.circle,
                          items: [
                            DropdownMenuItem(
                              value: 'online',
                              child: Row(
                                children: [
                                  Icon(Icons.check_circle,
                                      size: 18, color: theme.success),
                                  const SizedBox(width: 12),
                                  const Text('Online'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'offline',
                              child: Row(
                                children: [
                                  Icon(Icons.cancel,
                                      size: 18, color: theme.error),
                                  const SizedBox(width: 12),
                                  const Text('Offline'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'degraded',
                              child: Row(
                                children: [
                                  Icon(Icons.warning,
                                      size: 18, color: theme.warning),
                                  const SizedBox(width: 12),
                                  const Text('Degradado'),
                                ],
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'suspended',
                              child: Row(
                                children: [
                                  Icon(Icons.block,
                                      size: 18, color: theme.neutral),
                                  const SizedBox(width: 12),
                                  const Text('Suspendido'),
                                ],
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value!;
                            });
                          },
                          theme: theme,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // IP Address
                      _buildTextField(
                        controller: _ipController,
                        label: 'Dirección IP',
                        hint: '192.168.1.100',
                        icon: Icons.language,
                        theme: theme,
                      ),
                      const SizedBox(height: 16),

                      // Coordinates (auto-filled from location)
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _latitudeController,
                              label: 'Latitud',
                              hint: '19.4326',
                              icon: Icons.location_on,
                              keyboardType: TextInputType.number,
                              theme: theme,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _longitudeController,
                              label: 'Longitud',
                              hint: '-99.1332',
                              icon: Icons.location_on,
                              keyboardType: TextInputType.number,
                              theme: theme,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Required field note
                      Text(
                        '* Campos requeridos',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Footer Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: theme.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        _isLoading ? null : () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(color: theme.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            widget.device == null
                                ? 'Agregar'
                                : 'Guardar Cambios',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    IconData? icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    required AppTheme theme,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, color: theme.primary) : null,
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.error),
        ),
        filled: true,
        fillColor: theme.surface,
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    String? hint,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    String? Function(T?)? validator,
    required AppTheme theme,
    IconData? prefixIcon,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      isExpanded: true, // ← Evita overflow en móvil
      menuMaxHeight: 300, // ← Limita altura del menú
      icon: Icon(Icons.keyboard_arrow_down, color: theme.primary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: theme.primary, size: 20)
            : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
      ),
      // ← Mejora visual de items seleccionados (trunca texto largo)
      selectedItemBuilder: (context) {
        return items.map((item) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Text(
              item.value.toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: theme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }).toList();
      },
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedLocationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona una ubicación')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final deviceProvider = context.read<DeviceProvider>();

      final device = Device(
        id: widget.device?.id ??
            'device_${DateTime.now().millisecondsSinceEpoch}',
        serial: _serialController.text.trim(),
        mac: _macController.text.trim(),
        model: _modelController.text.trim(),
        type: _selectedType,
        firmware: _firmwareController.text.trim(),
        locationId: _selectedLocationId!,
        subscriberId: _selectedSubscriberId,
        status: widget.device != null ? _selectedStatus : 'online',
        latitude: double.tryParse(_latitudeController.text) ?? 19.4326,
        longitude: double.tryParse(_longitudeController.text) ?? -99.1332,
        ipAddress: _ipController.text.trim().isEmpty
            ? null
            : _ipController.text.trim(),
        lastHeartbeat: widget.device?.lastHeartbeat ?? DateTime.now(),
        uptimeSeconds: widget.device?.uptimeSeconds ?? 0,
        signalStrength:
            double.tryParse(_signalStrengthController.text) ?? -65.0,
        latency: widget.device?.latency ?? 15.0,
        downloadSpeed: widget.device?.downloadSpeed ?? 100.0,
        uploadSpeed: widget.device?.uploadSpeed ?? 50.0,
        packetLoss: widget.device?.packetLoss ?? 0.01,
        bandwidthLimit: int.tryParse(_bandwidthLimitController.text) ?? 0,
        qosProfileId: widget.device?.qosProfileId,
        lastReboot: widget.device?.lastReboot,
        notes: widget.device?.notes,
      );

      if (widget.device == null) {
        // Add mode
        await deviceProvider.addDevice(device);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Dispositivo agregado exitosamente'),
              backgroundColor: Color(0xFF059669),
            ),
          );
        }
      } else {
        // Edit mode
        await deviceProvider.updateDevice(device.id, device);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Dispositivo actualizado exitosamente'),
              backgroundColor: Color(0xFF0EA5E9),
            ),
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
