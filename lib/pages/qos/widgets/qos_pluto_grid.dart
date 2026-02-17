import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:provider/provider.dart';
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';
import 'qos_profile_form.dart';
import 'assign_profile_modal.dart';

/// QoSPlutoGrid - PlutoGrid para gestión de perfiles QoS en modo desktop
///
/// Columnas:
/// - Name (Nombre)
/// - Tier (Tipo: Residencial/Empresarial)
/// - Download Limit (Descarga Mbps)
/// - Upload Limit (Subida Mbps)
/// - Priority (Prioridad)
/// - Max Devices (Dispositivos Máx)
/// - Traffic Shaping (Modelado de Tráfico)
/// - Device Count (Dispositivos Usando)
/// - Acciones (Edit, Delete, Assign)
class QoSPlutoGrid extends StatefulWidget {
  const QoSPlutoGrid({super.key});

  @override
  State<QoSPlutoGrid> createState() => _QoSPlutoGridState();
}

class _QoSPlutoGridState extends State<QoSPlutoGrid> {
  PlutoGridStateManager? stateManager;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final themeMode = Theme.of(context).brightness;
    final qosProvider = context.watch<QoSProfileProvider>();

    return Container(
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
          key: ValueKey(themeMode),
          columns: _buildColumns(theme, qosProvider),
          rows: qosProvider.profileRows,
          onLoaded: (PlutoGridOnLoadedEvent event) {
            stateManager = event.stateManager;
          },
          configuration: PlutoGridConfiguration(
            style: PlutoGridStyleConfig(
              gridBackgroundColor: theme.surface,
              rowColor: theme.surface,
              activatedColor: theme.primary.withOpacity(0.1),
              checkedColor: theme.primary.withOpacity(0.3),
              cellColorInEditState: theme.surface,
              cellColorInReadOnlyState: theme.surface,
              columnTextStyle: TextStyle(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              cellTextStyle: TextStyle(
                color: theme.textPrimary,
                fontSize: 13,
              ),
              gridBorderColor: theme.border,
              borderColor: theme.border,
              activatedBorderColor: theme.primary,
              iconColor: theme.textSecondary,
              disabledIconColor: theme.textDisabled,
              menuBackgroundColor: theme.surface,
              enableColumnBorderVertical: true,
              enableColumnBorderHorizontal: true,
              enableCellBorderVertical: true,
              enableCellBorderHorizontal: true,
              rowHeight: 75,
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

  List<PlutoColumn> _buildColumns(
      AppTheme theme, QoSProfileProvider qosProvider) {
    return [
      // ID (hidden)
      PlutoColumn(
        title: 'ID',
        field: 'id',
        type: PlutoColumnType.text(),
        hide: true,
      ),

      // Name
      PlutoColumn(
        title: 'Nombre',
        field: 'name',
        type: PlutoColumnType.text(),
        width: 200,
        renderer: (ctx) {
          final name = ctx.cell.value as String;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(
                  Icons.network_check,
                  size: 18,
                  color: theme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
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
        },
      ),

      // Tier
      PlutoColumn(
        title: 'Tipo',
        field: 'tier',
        type: PlutoColumnType.text(),
        width: 140,
        renderer: (ctx) {
          final tier = ctx.cell.value as String;
          final isBusiness = tier == 'business';
          final backgroundColor = isBusiness ? theme.primary : theme.secondary;

          return Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: backgroundColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: backgroundColor, width: 1),
              ),
              child: Text(
                isBusiness ? 'Empresarial' : 'Residencial',
                style: TextStyle(
                  color: backgroundColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          );
        },
      ),

      // Download Limit
      PlutoColumn(
        title: 'Descarga',
        field: 'downloadLimit',
        type: PlutoColumnType.number(),
        width: 120,
        renderer: (ctx) {
          final limit = ctx.cell.value as int;
          return Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.download,
                  size: 16,
                  color: theme.success,
                ),
                const SizedBox(width: 4),
                Text(
                  limit >= 1000
                      ? '${(limit / 1000).toStringAsFixed(1)} Gbps'
                      : '$limit Mbps',
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        },
      ),

      // Upload Limit
      PlutoColumn(
        title: 'Subida',
        field: 'uploadLimit',
        type: PlutoColumnType.number(),
        width: 120,
        renderer: (ctx) {
          final limit = ctx.cell.value as int;
          return Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.upload,
                  size: 16,
                  color: theme.accent,
                ),
                const SizedBox(width: 4),
                Text(
                  limit >= 1000
                      ? '${(limit / 1000).toStringAsFixed(1)} Gbps'
                      : '$limit Mbps',
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        },
      ),

      // Priority
      PlutoColumn(
        title: 'Prioridad',
        field: 'priority',
        type: PlutoColumnType.text(),
        width: 130,
        renderer: (ctx) {
          final priority = ctx.cell.value as String;
          Color badgeColor;
          IconData icon;
          String label;

          switch (priority) {
            case 'critical':
              badgeColor = theme.error;
              icon = Icons.priority_high;
              label = 'Crítica';
              break;
            case 'high':
              badgeColor = theme.warning;
              icon = Icons.arrow_upward;
              label = 'Alta';
              break;
            case 'medium':
              badgeColor = theme.secondary;
              icon = Icons.remove;
              label = 'Media';
              break;
            case 'low':
              badgeColor = theme.neutral;
              icon = Icons.arrow_downward;
              label = 'Baja';
              break;
            default:
              badgeColor = theme.neutral;
              icon = Icons.help_outline;
              label = priority;
          }

          return Center(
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
                  const SizedBox(width: 4),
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

      // Max Devices
      PlutoColumn(
        title: 'Disp. Máx',
        field: 'maxDevices',
        type: PlutoColumnType.number(),
        width: 100,
        renderer: (ctx) {
          final maxDevices = ctx.cell.value as int;
          return Center(
            child: Text(
              maxDevices.toString(),
              style: TextStyle(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          );
        },
      ),

      // Traffic Shaping
      PlutoColumn(
        title: 'Modelado',
        field: 'trafficShaping',
        type: PlutoColumnType.text(),
        width: 110,
        renderer: (ctx) {
          final trafficShaping = ctx.cell.value as bool;
          return Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: trafficShaping
                    ? theme.success.withOpacity(0.15)
                    : theme.neutral.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: trafficShaping ? theme.success : theme.neutral,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    trafficShaping ? Icons.check : Icons.close,
                    size: 14,
                    color: trafficShaping ? theme.success : theme.neutral,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    trafficShaping ? 'Sí' : 'No',
                    style: TextStyle(
                      color: trafficShaping ? theme.success : theme.neutral,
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

      // Device Count
      PlutoColumn(
        title: 'Dispositivos',
        field: 'deviceCount',
        type: PlutoColumnType.number(),
        width: 120,
        renderer: (ctx) {
          final deviceCount = ctx.cell.value as int;
          return Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: theme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.router,
                    size: 14,
                    color: theme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    deviceCount.toString(),
                    style: TextStyle(
                      color: theme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),

      // Description (hidden)
      PlutoColumn(
        title: 'Descripción',
        field: 'description',
        type: PlutoColumnType.text(),
        hide: true,
      ),

      // Acciones
      PlutoColumn(
        title: 'Acciones',
        field: 'acciones',
        type: PlutoColumnType.text(),
        width: 180,
        enableSorting: false,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: false,
        renderer: (ctx) {
          final profile = ctx.row.cells['_objeto']?.value as QoSProfile;

          return Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Assign Button
                IconButton(
                  icon: Icon(
                    Icons.assignment,
                    color: theme.primary,
                    size: 18,
                  ),
                  onPressed: () => _handleAssign(profile),
                  tooltip: 'Asignar',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                // Edit Button
                IconButton(
                  icon: Icon(
                    Icons.edit,
                    color: theme.secondary,
                    size: 18,
                  ),
                  onPressed: () => _handleEdit(profile),
                  tooltip: 'Editar',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                // Delete Button
                IconButton(
                  icon: Icon(
                    Icons.delete,
                    color: theme.error,
                    size: 18,
                  ),
                  onPressed: () => _handleDelete(profile),
                  tooltip: 'Eliminar',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          );
        },
      ),

      // _objeto (hidden) - QoSProfile completo
      PlutoColumn(
        title: 'Objeto',
        field: '_objeto',
        type: PlutoColumnType.text(),
        hide: true,
      ),
    ];
  }

  void _handleAssign(QoSProfile profile) {
    showDialog(
      context: context,
      builder: (context) => AssignProfileModal(profile: profile),
    );
  }

  void _handleEdit(QoSProfile profile) {
    showDialog(
      context: context,
      builder: (context) => QoSProfileForm(profile: profile),
    );
  }

  void _handleDelete(QoSProfile profile) {
    final qosProvider = Provider.of<QoSProfileProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Perfil QoS'),
        content: Text(
          '¿Estás seguro de eliminar el perfil "${profile.name}"?\n\nEsta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            onPressed: () async {
              try {
                await qosProvider.deleteProfile(profile.id);
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Perfil eliminado exitosamente'),
                      backgroundColor: Color(0xFF059669),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: const Color(0xFFDC2626),
                    ),
                  );
                }
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
