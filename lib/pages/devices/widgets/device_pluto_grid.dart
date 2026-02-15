import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:provider/provider.dart';
import 'package:uyfi_network_intelligence/models/models.dart';
import 'package:uyfi_network_intelligence/providers/providers.dart';
import 'package:uyfi_network_intelligence/theme/theme.dart';
import 'package:uyfi_network_intelligence/pages/devices/widgets/device_form.dart';

class DevicePlutoGrid extends StatefulWidget {
  const DevicePlutoGrid({super.key});

  @override
  State<DevicePlutoGrid> createState() => _DevicePlutoGridState();
}

class _DevicePlutoGridState extends State<DevicePlutoGrid> {
  PlutoGridStateManager? stateManager;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final themeMode = Theme.of(context).brightness;
    final deviceProvider = context.watch<DeviceProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final subscriberProvider = context.watch<SubscriberProvider>();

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
          key: ValueKey(themeMode), // Force rebuild on theme change
          columns: _buildColumns(
              theme, deviceProvider, locationProvider, subscriberProvider),
          rows: deviceProvider.deviceRows,
          onLoaded: (event) {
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
            stateManager.setPageSize(20, notify: false); // 20 rows per page
            return PlutoPagination(stateManager);
          },
        ),
      ),
    );
  }

  List<PlutoColumn> _buildColumns(
    AppTheme theme,
    DeviceProvider deviceProvider,
    LocationProvider locationProvider,
    SubscriberProvider subscriberProvider,
  ) {
    return [
      // Serial
      PlutoColumn(
        title: 'Serial',
        field: 'serial',
        type: PlutoColumnType.text(),
        width: 140,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final serial = ctx.cell.value as String;
          final device = ctx.row.cells['_objeto']!.value as Device;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(
                  _getDeviceIcon(device.model),
                  size: 18,
                  color: theme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    serial,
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

      // MAC
      PlutoColumn(
        title: 'MAC',
        field: 'mac',
        type: PlutoColumnType.text(),
        width: 130,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
      ),

      // Model
      PlutoColumn(
        title: 'Modelo',
        field: 'model',
        type: PlutoColumnType.text(),
        width: 150,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
      ),

      // Type
      PlutoColumn(
        title: 'Tipo',
        field: 'type',
        type: PlutoColumnType.text(),
        width: 120,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final type = ctx.cell.value as String;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: type == 'residential'
                    ? theme.secondary.withOpacity(0.15)
                    : theme.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: type == 'residential' ? theme.secondary : theme.accent,
                  width: 1,
                ),
              ),
              child: Text(
                type == 'residential' ? 'Residencial' : 'Empresarial',
                style: TextStyle(
                  color: type == 'residential' ? theme.secondary : theme.accent,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          );
        },
      ),

      // Firmware
      PlutoColumn(
        title: 'Firmware',
        field: 'firmware',
        type: PlutoColumnType.text(),
        width: 100,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
      ),

      // Location
      PlutoColumn(
        title: 'Ubicación',
        field: 'location',
        type: PlutoColumnType.text(),
        width: 140,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final locationId = ctx.cell.value as String;
          final location = locationProvider.getLocationById(locationId);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(Icons.location_on, size: 16, color: theme.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    location?.name ?? 'Desconocida',
                    style: TextStyle(color: theme.textPrimary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),

      // Subscriber
      PlutoColumn(
        title: 'Suscriptor',
        field: 'subscriber',
        type: PlutoColumnType.text(),
        width: 150,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final subscriberId = ctx.cell.value as String?;
          final subscriber = subscriberId != null
              ? subscriberProvider.getSubscriberById(subscriberId)
              : null;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Text(
              subscriber?.name ?? 'Sin asignar',
              style: TextStyle(
                color: subscriber != null
                    ? theme.textPrimary
                    : theme.textSecondary,
                fontStyle:
                    subscriber == null ? FontStyle.italic : FontStyle.normal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
      ),

      // Status
      PlutoColumn(
        title: 'Estado',
        field: 'status',
        type: PlutoColumnType.text(),
        width: 130,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final status = ctx.cell.value as String;
          Color badgeColor;
          IconData icon;

          switch (status.toLowerCase()) {
            case 'online':
              badgeColor = theme.success;
              icon = Icons.check_circle;
              break;
            case 'offline':
              badgeColor = theme.error;
              icon = Icons.cancel;
              break;
            case 'degraded':
              badgeColor = theme.warning;
              icon = Icons.warning;
              break;
            case 'suspended':
              badgeColor = theme.neutral;
              icon = Icons.block;
              break;
            case 'rebooting':
              badgeColor = theme.secondary;
              icon = Icons.refresh;
              break;
            default:
              badgeColor = theme.neutral;
              icon = Icons.help_outline;
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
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
                    status.toUpperCase(),
                    style: TextStyle(
                      color: badgeColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),

      // Latency
      PlutoColumn(
        title: 'Latencia',
        field: 'latency',
        type: PlutoColumnType.number(),
        width: 100,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final latency = ctx.cell.value as double;
          Color textColor;

          if (latency < 20) {
            textColor = theme.success;
          } else if (latency < 50) {
            textColor = theme.warning;
          } else {
            textColor = theme.error;
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Text(
              '${latency.toStringAsFixed(0)} ms',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),

      // Uptime %
      PlutoColumn(
        title: 'Uptime %',
        field: 'uptime',
        type: PlutoColumnType.number(),
        width: 100,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final uptimeSeconds = ctx.cell.value as int;
          final totalSeconds = 30 * 24 * 60 * 60; // Last 30 days
          final uptimePercent =
              ((uptimeSeconds / totalSeconds) * 100).clamp(0.0, 100.0);

          Color textColor;
          if (uptimePercent >= 99.0) {
            textColor = theme.success;
          } else if (uptimePercent >= 95.0) {
            textColor = theme.warning;
          } else {
            textColor = theme.error;
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Text(
              '${uptimePercent.toStringAsFixed(1)}%',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),

      // Actions
      PlutoColumn(
        title: 'Acciones',
        field: 'acciones',
        type: PlutoColumnType.text(),
        width: 180,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: false,
        enableSorting: false,
        enableFilterMenuItem: false,
        renderer: (ctx) {
          final device = ctx.row.cells['_objeto']!.value as Device;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Edit
                IconButton(
                  onPressed: () => _handleEdit(context, device),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  color: theme.primary,
                  tooltip: 'Editar',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                // Reboot
                IconButton(
                  onPressed: () => _handleReboot(context, device),
                  icon: const Icon(Icons.refresh, size: 18),
                  color: theme.secondary,
                  tooltip: 'Reiniciar',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                // Suspend/Reactivate
                IconButton(
                  onPressed: () => _handleSuspend(context, device),
                  icon: Icon(
                    device.status == 'suspended'
                        ? Icons.play_arrow
                        : Icons.block,
                    size: 18,
                  ),
                  color: device.status == 'suspended'
                      ? theme.success
                      : theme.neutral,
                  tooltip:
                      device.status == 'suspended' ? 'Reactivar' : 'Suspender',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                // Delete
                IconButton(
                  onPressed: () => _handleDelete(context, device),
                  icon: const Icon(Icons.delete_outlined, size: 18),
                  color: theme.error,
                  tooltip: 'Eliminar',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          );
        },
      ),

      // Hidden column with device object
      PlutoColumn(
        title: '_objeto',
        field: '_objeto',
        type: PlutoColumnType.text(),
        hide: true,
      ),
    ];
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
    final theme = Theme.of(context).extension<AppTheme>()!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            child:
                Text('Cancelar', style: TextStyle(color: theme.textSecondary)),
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
      ),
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
