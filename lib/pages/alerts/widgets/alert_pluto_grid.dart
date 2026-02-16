import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:provider/provider.dart';
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';
import '../../../functions/date_time_format.dart' as dtf;

class AlertPlutoGrid extends StatefulWidget {
  const AlertPlutoGrid({super.key});

  @override
  State<AlertPlutoGrid> createState() => _AlertPlutoGridState();
}

class _AlertPlutoGridState extends State<AlertPlutoGrid> {
  PlutoGridStateManager? stateManager;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final themeMode = Theme.of(context).brightness;
    final alertProvider = context.watch<AlertProvider>();
    final deviceProvider = context.watch<DeviceProvider>();
    final locationProvider = context.watch<LocationProvider>();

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
          columns: _buildColumns(
              theme, alertProvider, deviceProvider, locationProvider),
          rows: alertProvider.alertRows,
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
              rowHeight: 75,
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

  List<PlutoColumn> _buildColumns(
    AppTheme theme,
    AlertProvider alertProvider,
    DeviceProvider deviceProvider,
    LocationProvider locationProvider,
  ) {
    return [
      // Severity
      PlutoColumn(
        title: 'Severidad',
        field: 'severity',
        type: PlutoColumnType.text(),
        width: 130,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final severity = ctx.cell.value as String;
          Color badgeColor;
          IconData icon;

          switch (severity.toLowerCase()) {
            case 'critical':
              badgeColor = theme.error;
              icon = Icons.error;
              break;
            case 'warning':
              badgeColor = theme.warning;
              icon = Icons.warning_amber;
              break;
            case 'info':
              badgeColor = theme.secondary;
              icon = Icons.info;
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
                    severity == 'critical'
                        ? 'Crítico'
                        : severity == 'warning'
                            ? 'Advertencia'
                            : 'Info',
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

      // Type
      PlutoColumn(
        title: 'Tipo',
        field: 'type',
        type: PlutoColumnType.text(),
        width: 180,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final type = ctx.cell.value as String;
          IconData icon;
          String label;

          switch (type.toLowerCase()) {
            case 'offline':
              icon = Icons.warning_amber_rounded;
              label = 'Offline';
              break;
            case 'high_latency':
              icon = Icons.access_time;
              label = 'Latencia Alta';
              break;
            case 'bandwidth_exceeded':
              icon = Icons.trending_up;
              label = 'Ancho de Banda Excedido';
              break;
            case 'firmware_update':
              icon = Icons.system_update;
              label = 'Actualización FW';
              break;
            case 'security':
              icon = Icons.security;
              label = 'Seguridad';
              break;
            default:
              icon = Icons.info_outline;
              label = 'General';
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(icon, size: 16, color: theme.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: theme.textPrimary,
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

      // Device
      PlutoColumn(
        title: 'Dispositivo',
        field: 'deviceId',
        type: PlutoColumnType.text(),
        width: 140,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final deviceId = ctx.cell.value as String;
          final device = deviceProvider.getDeviceById(deviceId);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(Icons.router, size: 16, color: theme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    device?.serial ?? 'Desconocido',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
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
          final deviceId = ctx.row.cells['deviceId']!.value as String;
          final device = deviceProvider.getDeviceById(deviceId);
          final location = device != null
              ? locationProvider.getLocationById(device.locationId)
              : null;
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

      // Message
      PlutoColumn(
        title: 'Mensaje',
        field: 'message',
        type: PlutoColumnType.text(),
        width: 280,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final message = ctx.cell.value as String;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Text(
              message,
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          );
        },
      ),

      // Timestamp
      PlutoColumn(
        title: 'Fecha/Hora',
        field: 'timestamp',
        type: PlutoColumnType.text(),
        width: 180,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final timestamp = ctx.cell.value as DateTime;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Text(
              dtf.dateTimeFormat(timestamp),
              style: TextStyle(
                color: theme.textSecondary,
                fontSize: 13,
              ),
            ),
          );
        },
      ),

      // Status
      PlutoColumn(
        title: 'Estado',
        field: 'resolved',
        type: PlutoColumnType.text(),
        width: 120,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: true,
        renderer: (ctx) {
          final resolved = ctx.cell.value as bool;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: resolved
                    ? theme.success.withOpacity(0.15)
                    : theme.error.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: resolved ? theme.success : theme.error,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    resolved ? Icons.check_circle : Icons.cancel,
                    size: 14,
                    color: resolved ? theme.success : theme.error,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    resolved ? 'Resuelta' : 'Activa',
                    style: TextStyle(
                      color: resolved ? theme.success : theme.error,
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

      // Actions
      PlutoColumn(
        title: 'Acciones',
        field: 'acciones',
        type: PlutoColumnType.text(),
        width: 150,
        enableColumnDrag: false,
        enableContextMenu: false,
        enableDropToResize: false,
        enableSorting: false,
        enableFilterMenuItem: false,
        renderer: (ctx) {
          final alert = ctx.row.cells['_objeto']!.value as Alert;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // View Details
                IconButton(
                  onPressed: () => _handleViewDetails(
                      context, alert, deviceProvider, locationProvider),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  color: theme.primary,
                  tooltip: 'Ver Detalles',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                // Resolve (only if not resolved)
                if (!alert.resolved)
                  IconButton(
                    onPressed: () => _handleResolve(context, alert),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    color: theme.success,
                    tooltip: 'Resolver',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          );
        },
      ),

      // Hidden column with alert object
      PlutoColumn(
        title: '_objeto',
        field: '_objeto',
        type: PlutoColumnType.text(),
        hide: true,
      ),
    ];
  }

  Future<void> _handleResolve(BuildContext context, Alert alert) async {
    final theme = AppTheme.of(context);
    final alertProvider = Provider.of<AlertProvider>(context, listen: false);

    // Mostrar dialog para notas
    final notesController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: theme.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle_outline, color: theme.success),
              const SizedBox(width: 12),
              const Text('Resolver Alerta'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Agregar notas sobre la resolución:',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLength: 200,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Notas (opcional)',
                  filled: true,
                  fillColor: theme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: theme.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: theme.border),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.success,
                foregroundColor: Colors.white,
              ),
              child: const Text('Resolver'),
            ),
          ],
        );
      },
    );

    if (result == true && context.mounted) {
      try {
        await alertProvider.resolveAlert(
          alert.id,
          resolvedBy: 'Admin',
          notes: notesController.text.trim().isEmpty
              ? null
              : notesController.text.trim(),
        );

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Alerta resuelta exitosamente'),
              backgroundColor: Color(0xFF059669),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: const Color(0xFFDC2626),
            ),
          );
        }
      }
    }

    notesController.dispose();
  }

  void _handleViewDetails(
    BuildContext context,
    Alert alert,
    DeviceProvider deviceProvider,
    LocationProvider locationProvider,
  ) {
    final theme = AppTheme.of(context);

    // Buscar device y location
    final device = deviceProvider.devices.firstWhere(
      (d) => d.id == alert.deviceId,
      orElse: () => Device(
        id: '',
        serial: 'Desconocido',
        mac: '',
        model: '',
        type: '',
        firmware: '',
        locationId: '',
        status: '',
        latitude: 0,
        longitude: 0,
        uptimeSeconds: 0,
        signalStrength: 0,
        latency: 0,
        downloadSpeed: 0,
        uploadSpeed: 0,
        packetLoss: 0,
        bandwidthLimit: 0,
      ),
    );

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

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            Icon(
              _getSeverityIcon(alert.severity),
              color: _getSeverityColor(theme, alert.severity),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Detalles de Alerta')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Severity + Type
              Row(
                children: [
                  // Severity badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getSeverityColor(theme, alert.severity)
                          .withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _getSeverityColor(theme, alert.severity),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getSeverityIcon(alert.severity),
                          size: 14,
                          color: _getSeverityColor(theme, alert.severity),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          alert.severity == 'critical'
                              ? 'Crítico'
                              : alert.severity == 'warning'
                                  ? 'Advertencia'
                                  : 'Info',
                          style: TextStyle(
                            color: _getSeverityColor(theme, alert.severity),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Type badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.secondary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.secondary, width: 1),
                    ),
                    child: Text(
                      _getTypeLabel(alert.type),
                      style: TextStyle(
                        color: theme.secondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              // Message
              _buildDetailRow(
                theme: theme,
                icon: Icons.message,
                label: 'Mensaje',
                value: alert.message,
              ),

              const SizedBox(height: 12),

              // Device
              _buildDetailRow(
                theme: theme,
                icon: Icons.router,
                label: 'Dispositivo',
                value: device.serial,
              ),

              const SizedBox(height: 12),

              // Location
              _buildDetailRow(
                theme: theme,
                icon: Icons.location_on,
                label: 'Ubicación',
                value: location.name,
              ),

              const SizedBox(height: 12),

              // Timestamp
              _buildDetailRow(
                theme: theme,
                icon: Icons.access_time,
                label: 'Fecha',
                value: dtf.dateTimeFormat(alert.timestamp),
              ),

              const SizedBox(height: 12),

              // Status
              _buildDetailRow(
                theme: theme,
                icon: alert.resolved ? Icons.check_circle : Icons.cancel,
                label: 'Estado',
                value: alert.resolved ? 'Resuelta' : 'Activa',
              ),

              if (alert.resolved && alert.resolvedAt != null) ...[
                const SizedBox(height: 12),
                _buildDetailRow(
                  theme: theme,
                  icon: Icons.access_time,
                  label: 'Resuelta el',
                  value: dtf.dateTimeFormat(alert.resolvedAt!),
                ),
              ],

              if (alert.resolved && alert.resolvedBy != null) ...[
                const SizedBox(height: 12),
                _buildDetailRow(
                  theme: theme,
                  icon: Icons.person,
                  label: 'Resuelta por',
                  value: alert.resolvedBy!,
                ),
              ],

              if (alert.notes != null && alert.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildDetailRow(
                  theme: theme,
                  icon: Icons.notes,
                  label: 'Notas',
                  value: alert.notes!,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required AppTheme theme,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: theme.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getSeverityIcon(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return Icons.error;
      case 'warning':
        return Icons.warning_amber;
      case 'info':
        return Icons.info;
      default:
        return Icons.help_outline;
    }
  }

  Color _getSeverityColor(AppTheme theme, String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return theme.error;
      case 'warning':
        return theme.warning;
      case 'info':
        return theme.secondary;
      default:
        return theme.neutral;
    }
  }

  String _getTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'offline':
        return 'Offline';
      case 'high_latency':
        return 'Latencia Alta';
      case 'bandwidth_exceeded':
        return 'Ancho de Banda Excedido';
      case 'firmware_update':
        return 'Actualización FW';
      case 'security':
        return 'Seguridad';
      default:
        return 'General';
    }
  }
}
