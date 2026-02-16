import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/models.dart';
import '../../../providers/subscriber_provider.dart';
import '../../../theme/theme.dart';

/// SubscriberFormDialog - Modal para agregar/editar suscriptores
///
/// Campos:
/// - Nombre* (requerido)
/// - Email* (requerido, validación formato)
/// - Teléfono (opcional)
/// - Plan de Servicio* (dropdown)
/// - Límite de Ancho de Banda (Mbps)
/// - Estado de Cuenta (dropdown - solo edit)
/// - Dirección de Facturación (opcional)
/// - Notas (opcional)
class SubscriberFormDialog extends StatefulWidget {
  final Subscriber? subscriber; // null = Add mode, objeto = Edit mode

  const SubscriberFormDialog({
    super.key,
    this.subscriber,
  });

  @override
  State<SubscriberFormDialog> createState() => _SubscriberFormDialogState();
}

class _SubscriberFormDialogState extends State<SubscriberFormDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controllers
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bandwidthLimitController;
  late final TextEditingController _billingAddressController;
  late final TextEditingController _notesController;

  // Dropdown states
  String? _selectedServicePlan;
  String? _selectedAccountStatus;

  // Service Plans disponibles (deben coincidir con mock_data.dart)
  final List<String> _servicePlans = [
    'Residencial Básico',
    'Residencial Estándar',
    'Residencial Premium',
    'Residencial Ultra',
    'Empresarial Básico',
    'Empresarial Estándar',
    'Empresarial Premium',
    'Empresarial Enterprise',
  ];

  // Account Status opciones
  final List<String> _accountStatuses = [
    'active',
    'suspended',
    'limited',
  ];

  @override
  void initState() {
    super.initState();

    // Inicializar controllers
    _nameController =
        TextEditingController(text: widget.subscriber?.name ?? '');
    _emailController =
        TextEditingController(text: widget.subscriber?.email ?? '');
    _phoneController =
        TextEditingController(text: widget.subscriber?.phone ?? '');
    _bandwidthLimitController = TextEditingController(
      text: widget.subscriber?.bandwidthLimit.toString() ?? '100',
    );
    _billingAddressController = TextEditingController(
      text: widget.subscriber?.billingAddress ?? '',
    );
    _notesController =
        TextEditingController(text: widget.subscriber?.notes ?? '');

    // Inicializar dropdowns
    _selectedServicePlan =
        widget.subscriber?.servicePlan ?? _servicePlans[1]; // Default: 100Mbps
    _selectedAccountStatus = widget.subscriber?.accountStatus ?? 'active';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bandwidthLimitController.dispose();
    _billingAddressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final subscriberProvider = context.read<SubscriberProvider>();

      // Extraer bandwidth limit del service plan si no se especificó
      int bandwidthLimit = int.tryParse(_bandwidthLimitController.text) ?? 100;

      final newSubscriber = Subscriber(
        id: widget.subscriber?.id ??
            'SUB-${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        accountStatus: _selectedAccountStatus!,
        servicePlan: _selectedServicePlan!,
        bandwidthLimit: bandwidthLimit,
        deviceIds: widget.subscriber?.deviceIds ?? [],
        createdAt: widget.subscriber?.createdAt ?? DateTime.now(),
        billingAddress: _billingAddressController.text.trim().isEmpty
            ? null
            : _billingAddressController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (widget.subscriber == null) {
        // Add mode
        await subscriberProvider.addSubscriber(newSubscriber);
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Suscriptor ${newSubscriber.name} agregado exitosamente'),
            backgroundColor: const Color(0xFF059669), // Success green
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        // Edit mode
        await subscriberProvider.updateSubscriber(
            widget.subscriber!.id, newSubscriber);
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Suscriptor ${newSubscriber.name} actualizado exitosamente'),
            backgroundColor: const Color(0xFF0EA5E9), // Info blue
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFDC2626), // Error red
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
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
        filled: true,
        fillColor: theme.surface,
      ),
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required IconData icon,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required void Function(T?) onChanged,
  }) {
    final theme = AppTheme.of(context);

    return DropdownButtonFormField<T>(
      value: value,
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
        filled: true,
        fillColor: theme.surface,
      ),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(itemLabel(item)),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Requerido' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final isEditMode = widget.subscriber != null;

    return Dialog(
      backgroundColor: theme.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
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
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isEditMode ? Icons.edit : Icons.person_add,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEditMode ? 'Editar Suscriptor' : 'Agregar Suscriptor',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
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

            // Form Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTextField(
                        controller: _nameController,
                        label: 'Nombre Completo *',
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nombre requerido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _emailController,
                        label: 'Email *',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email requerido';
                          }
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                              .hasMatch(value)) {
                            return 'Formato de email inválido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _phoneController,
                        label: 'Teléfono',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      _buildDropdown<String>(
                        label: 'Plan de Servicio *',
                        icon: Icons.router_outlined,
                        value: _selectedServicePlan,
                        items: _servicePlans,
                        itemLabel: (item) => item,
                        onChanged: (value) {
                          setState(() => _selectedServicePlan = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _bandwidthLimitController,
                        label: 'Límite de Ancho de Banda (Mbps) *',
                        icon: Icons.speed_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Límite requerido';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Debe ser un número';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      if (isEditMode) ...[
                        _buildDropdown<String>(
                          label: 'Estado de Cuenta *',
                          icon: Icons.verified_user_outlined,
                          value: _selectedAccountStatus,
                          items: _accountStatuses,
                          itemLabel: (status) {
                            switch (status) {
                              case 'active':
                                return 'Activo';
                              case 'suspended':
                                return 'Suspendido';
                              case 'limited':
                                return 'Limitado';
                              default:
                                return status;
                            }
                          },
                          onChanged: (value) {
                            setState(() => _selectedAccountStatus = value);
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      _buildTextField(
                        controller: _billingAddressController,
                        label: 'Dirección de Facturación',
                        icon: Icons.location_on_outlined,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _notesController,
                        label: 'Notas',
                        icon: Icons.note_outlined,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Footer Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: theme.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed:
                        _isLoading ? null : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: theme.border),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                    ),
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
                          horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(isEditMode ? 'Actualizar' : 'Agregar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
