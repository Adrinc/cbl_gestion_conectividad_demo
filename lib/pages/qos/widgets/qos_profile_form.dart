import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';

/// QoSProfileForm - Formulario para crear/editar perfiles QoS
///
/// Campos:
/// - Name (required)
/// - Tier (residential/business) (required)
/// - Download Limit (Mbps) (required)
/// - Upload Limit (Mbps) (required)
/// - Priority (low/medium/high/critical) (required)
/// - Max Devices (required)
/// - Traffic Shaping (toggle)
/// - Description (optional)
class QoSProfileForm extends StatefulWidget {
  final QoSProfile? profile; // Si es null, modo Create. Si no, modo Edit.

  const QoSProfileForm({
    super.key,
    this.profile,
  });

  @override
  State<QoSProfileForm> createState() => _QoSProfileFormState();
}

class _QoSProfileFormState extends State<QoSProfileForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _downloadLimitController;
  late TextEditingController _uploadLimitController;
  late TextEditingController _maxDevicesController;
  late TextEditingController _descriptionController;

  // Dropdown states
  String _selectedTier = 'residential';
  String _selectedPriority = 'medium';
  bool _trafficShaping = false;

  // Tier options
  final List<Map<String, String>> _tierOptions = [
    {'value': 'residential', 'label': 'Residencial'},
    {'value': 'business', 'label': 'Empresarial'},
  ];

  // Priority options
  final List<Map<String, String>> _priorityOptions = [
    {'value': 'low', 'label': 'Baja'},
    {'value': 'medium', 'label': 'Media'},
    {'value': 'high', 'label': 'Alta'},
    {'value': 'critical', 'label': 'Crítica'},
  ];

  @override
  void initState() {
    super.initState();

    // Inicializar controllers
    _nameController = TextEditingController(text: widget.profile?.name ?? '');
    _downloadLimitController = TextEditingController(
        text: widget.profile?.downloadLimit.toString() ?? '');
    _uploadLimitController = TextEditingController(
        text: widget.profile?.uploadLimit.toString() ?? '');
    _maxDevicesController = TextEditingController(
        text: widget.profile?.maxDevices.toString() ?? '10');
    _descriptionController =
        TextEditingController(text: widget.profile?.description ?? '');

    // Inicializar dropdowns y toggle
    if (widget.profile != null) {
      _selectedTier = widget.profile!.tier;
      _selectedPriority = widget.profile!.priority;
      _trafficShaping = widget.profile!.trafficShaping;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _downloadLimitController.dispose();
    _uploadLimitController.dispose();
    _maxDevicesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final qosProvider = Provider.of<QoSProfileProvider>(context, listen: false);

    final profile = QoSProfile(
      id: widget.profile?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      tier: _selectedTier,
      downloadLimit: int.parse(_downloadLimitController.text.trim()),
      uploadLimit: int.parse(_uploadLimitController.text.trim()),
      priority: _selectedPriority,
      maxDevices: int.parse(_maxDevicesController.text.trim()),
      trafficShaping: _trafficShaping,
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
    );

    try {
      if (widget.profile == null) {
        // Crear nuevo profile
        await qosProvider.addProfile(profile);
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Perfil QoS creado exitosamente'),
              backgroundColor: Color(0xFF059669),
            ),
          );
        }
      } else {
        // Actualizar profile existente
        await qosProvider.updateProfile(widget.profile!.id, profile);
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Perfil QoS actualizado exitosamente'),
              backgroundColor: Color(0xFF0EA5E9),
            ),
          );
        }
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    final theme = AppTheme.of(context);

    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: theme.primary),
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
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required IconData icon,
    required T value,
    required List<Map<String, String>> items,
    required void Function(T?) onChanged,
    IconData? itemIcon,
  }) {
    final theme = AppTheme.of(context);

    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true, // ← Evita overflow en móvil
      menuMaxHeight: 300, // ← Limita altura del menú
      icon: Icon(Icons.keyboard_arrow_down, color: theme.primary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: theme.primary, size: 20),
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
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item['value'] as T,
          child: Row(
            children: [
              if (itemIcon != null) ...[
                Icon(
                  itemIcon,
                  size: 18,
                  color: theme.primary,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  item['label']!,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: theme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Requerido' : null,
      // ← Trunca texto cuando está seleccionado
      selectedItemBuilder: (context) {
        return items.map((item) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Text(
              item['label']!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }).toList();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final isEditMode = widget.profile != null;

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
                  isEditMode ? Icons.edit : Icons.add_circle_outline,
                  color: theme.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isEditMode ? 'Editar Perfil QoS' : 'Crear Perfil QoS',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: theme.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Form
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Name
                      _buildTextField(
                        controller: _nameController,
                        label: 'Nombre del Perfil *',
                        icon: Icons.label,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Requerido'
                                : null,
                      ),

                      const SizedBox(height: 16),

                      // Tier + Priority (Responsive: Column en móvil, Row en desktop)
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isSmallScreen = constraints.maxWidth < 500;

                          if (isSmallScreen) {
                            // ← Pantallas pequeñas: Column (evita overflow)
                            return Column(
                              children: [
                                _buildDropdown<String>(
                                  label: 'Tipo *',
                                  icon: Icons.category,
                                  value: _selectedTier,
                                  items: _tierOptions,
                                  itemIcon: Icons.business_center,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedTier = value!;
                                    });
                                  },
                                ),
                                const SizedBox(height: 16),
                                _buildDropdown<String>(
                                  label: 'Prioridad *',
                                  icon: Icons.flag,
                                  value: _selectedPriority,
                                  items: _priorityOptions,
                                  itemIcon: Icons.priority_high,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedPriority = value!;
                                    });
                                  },
                                ),
                              ],
                            );
                          } else {
                            // ← Pantallas grandes: Row (layout original)
                            return Row(
                              children: [
                                Expanded(
                                  child: _buildDropdown<String>(
                                    label: 'Tipo *',
                                    icon: Icons.category,
                                    value: _selectedTier,
                                    items: _tierOptions,
                                    itemIcon: Icons.business_center,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedTier = value!;
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildDropdown<String>(
                                    label: 'Prioridad *',
                                    icon: Icons.flag,
                                    value: _selectedPriority,
                                    items: _priorityOptions,
                                    itemIcon: Icons.priority_high,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedPriority = value!;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            );
                          }
                        },
                      ),

                      const SizedBox(height: 16),

                      // Download + Upload Limits
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _downloadLimitController,
                              label: 'Download (Mbps) *',
                              icon: Icons.arrow_downward,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Requerido';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Número inválido';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _uploadLimitController,
                              label: 'Upload (Mbps) *',
                              icon: Icons.arrow_upward,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Requerido';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Número inválido';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Max Devices
                      _buildTextField(
                        controller: _maxDevicesController,
                        label: 'Máximo de Dispositivos *',
                        icon: Icons.devices,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Requerido';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Número inválido';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Traffic Shaping Toggle
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: theme.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.track_changes, color: theme.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Traffic Shaping',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: theme.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Habilitar control avanzado de tráfico',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _trafficShaping,
                              onChanged: (value) {
                                setState(() {
                                  _trafficShaping = value;
                                });
                              },
                              activeColor: theme.success,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Description
                      _buildTextField(
                        controller: _descriptionController,
                        label: 'Descripción (opcional)',
                        icon: Icons.notes,
                      ),
                    ],
                  ),
                ),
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
                    onPressed: _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(isEditMode ? 'Actualizar' : 'Crear'),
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
