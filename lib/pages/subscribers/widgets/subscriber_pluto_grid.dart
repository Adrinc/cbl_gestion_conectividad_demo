import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pluto_grid/pluto_grid.dart';
import '../../../models/models.dart';
import '../../../providers/subscriber_provider.dart';
import '../../../theme/theme.dart';
import 'subscriber_form.dart';
import 'subscriber_detail_modal.dart';

/// SubscriberPlutoGrid - Tabla desktop para gestión de suscriptores
///
/// Columnas:
/// - Nombre
/// - Email
/// - Teléfono
/// - Plan de Servicio
/// - Cant. Devices
/// - Límite BW (Mbps)
/// - Estado
/// - Acciones (View details, Edit, Delete)
class SubscriberPlutoGrid extends StatefulWidget {
  const SubscriberPlutoGrid({super.key});

  @override
  State<SubscriberPlutoGrid> createState() => _SubscriberPlutoGridState();
}

class _SubscriberPlutoGridState extends State<SubscriberPlutoGrid> {
  PlutoGridStateManager? stateManager;

  List<PlutoColumn> _buildColumns(
      AppTheme theme, SubscriberProvider subscriberProvider) {
    return [
      // Nombre
      PlutoColumn(
        title: 'Nombre',
        field: 'name',
        type: PlutoColumnType.text(),
        width: 180,
        renderer: (rendererContext) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(Icons.person, size: 16, color: theme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    rendererContext.cell.value,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),

      // Email
      PlutoColumn(
        title: 'Email',
        field: 'email',
        type: PlutoColumnType.text(),
        width: 200,
      ),

      // Teléfono
      PlutoColumn(
        title: 'Teléfono',
        field: 'phone',
        type: PlutoColumnType.text(),
        width: 130,
        renderer: (rendererContext) {
          final phone = rendererContext.cell.value as String;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Text(
              phone.isEmpty ? 'N/A' : phone,
              style: TextStyle(
                color: phone.isEmpty ? theme.textDisabled : theme.textPrimary,
                fontStyle: phone.isEmpty ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          );
        },
      ),

      // Plan de Servicio
      PlutoColumn(
        title: 'Plan de Servicio',
        field: 'servicePlan',
        type: PlutoColumnType.text(),
        width: 160,
        renderer: (rendererContext) {
          final plan = rendererContext.cell.value as String;
          final isBusiness = plan.toLowerCase().contains('empresarial');

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isBusiness
                    ? theme.accent.withOpacity(0.15)
                    : theme.secondary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                plan,
                style: TextStyle(
                  color: isBusiness ? theme.accent : theme.secondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),

      // Cantidad de Devices
      PlutoColumn(
        title: 'Devices',
        field: 'deviceCount',
        type: PlutoColumnType.number(),
        width: 90,
        renderer: (rendererContext) {
          final count = rendererContext.cell.value as int;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: count > 0
                    ? theme.primary.withOpacity(0.1)
                    : theme.neutral.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: count > 0 ? theme.primary : theme.neutral,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),

      // Límite de Ancho de Banda
      PlutoColumn(
        title: 'Límite BW',
        field: 'bandwidthLimit',
        type: PlutoColumnType.number(),
        width: 110,
        renderer: (rendererContext) {
          final limit = rendererContext.cell.value as int;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerRight,
            child: Text(
              '${limit} Mbps',
              style: TextStyle(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),

      // Estado de Cuenta
      PlutoColumn(
        title: 'Estado',
        field: 'accountStatus',
        type: PlutoColumnType.text(),
        width: 130,
        renderer: (rendererContext) {
          final status = rendererContext.cell.value as String;
          Color badgeColor;
          IconData icon;
          String label;

          switch (status.toLowerCase()) {
            case 'active':
              badgeColor = const Color(0xFF059669);
              icon = Icons.check_circle;
              label = 'ACTIVO';
              break;
            case 'suspended':
              badgeColor = const Color(0xFF64748B);
              icon = Icons.block;
              label = 'SUSPENDIDO';
              break;
            case 'limited':
              badgeColor = const Color(0xFFF59E0B);
              icon = Icons.warning;
              label = 'LIMITADO';
              break;
            default:
              badgeColor = const Color(0xFF64748B);
              icon = Icons.help_outline;
              label = status.toUpperCase();
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: badgeColor, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: badgeColor),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: badgeColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),

      // Acciones
      PlutoColumn(
        title: 'Acciones',
        field: 'actions',
        type: PlutoColumnType.text(),
        width: 160,
        renderer: (rendererContext) {
          final subscriber =
              rendererContext.row.cells['_objeto']!.value as Subscriber;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // View Details
                IconButton(
                  onPressed: () => _handleViewDetails(subscriber),
                  icon: Icon(Icons.visibility, color: theme.primary, size: 20),
                  tooltip: 'Ver Detalles',
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
                // Edit
                IconButton(
                  onPressed: () => _handleEdit(subscriber),
                  icon: Icon(Icons.edit, color: theme.primary, size: 20),
                  tooltip: 'Editar',
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
                // Delete
                IconButton(
                  onPressed: () => _handleDelete(subscriber),
                  icon: Icon(Icons.delete, color: theme.error, size: 20),
                  tooltip: 'Eliminar',
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ],
            ),
          );
        },
      ),

      // Columna oculta para objeto completo
      PlutoColumn(
        title: '_objeto',
        field: '_objeto',
        type: PlutoColumnType.text(),
        hide: true,
      ),
    ];
  }

  void _handleViewDetails(Subscriber subscriber) {
    showDialog(
      context: context,
      builder: (context) => SubscriberDetailModal(subscriber: subscriber),
    );
  }

  void _handleEdit(Subscriber subscriber) {
    showDialog(
      context: context,
      builder: (context) => SubscriberFormDialog(subscriber: subscriber),
    );
  }

  void _handleDelete(Subscriber subscriber) async {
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

    if (confirm != true || !mounted) return;

    try {
      await context.read<SubscriberProvider>().deleteSubscriber(subscriber.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Suscriptor ${subscriber.name} eliminado exitosamente'),
          backgroundColor: const Color(0xFFDC2626),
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

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final themeMode = Theme.of(context).brightness;
    final subscriberProvider = context.watch<SubscriberProvider>();

    return Container(
      key: ValueKey(themeMode), // Forzar rebuild en cambio de tema
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: theme.textPrimary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: PlutoGrid(
          columns: _buildColumns(theme, subscriberProvider),
          rows: subscriberProvider.subscriberRows,
          onLoaded: (PlutoGridOnLoadedEvent event) {
            stateManager = event.stateManager;
            stateManager!.setShowColumnFilter(true);
          },
          configuration: PlutoGridConfiguration(
            style: PlutoGridStyleConfig(
              gridBackgroundColor: theme.surface,
              rowColor: theme.surface,
              activatedColor: theme.primary.withOpacity(0.1),
              checkedColor: theme.primary.withOpacity(0.15),
              cellColorInEditState: theme.surface,
              cellColorInReadOnlyState: theme.surface,
              menuBackgroundColor: theme.surface,
              gridBorderColor: theme.border,
              borderColor: theme.border,
              activatedBorderColor: theme.primary,
              inactivatedBorderColor: theme.border,
              iconColor: theme.textSecondary,
              disabledIconColor: theme.textDisabled,
              columnTextStyle: TextStyle(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              cellTextStyle: TextStyle(
                color: theme.textPrimary,
                fontSize: 14,
              ),
              columnFilterHeight: 45,
              defaultColumnFilterPadding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            columnSize: const PlutoGridColumnSizeConfig(
              autoSizeMode: PlutoAutoSizeMode.scale,
              resizeMode: PlutoResizeMode.normal,
            ),
          ),
          createFooter: (stateManager) {
            stateManager.setPageSize(20, notify: false);
            return PlutoPagination(stateManager);
          },
        ),
      ),
    );
  }
}
