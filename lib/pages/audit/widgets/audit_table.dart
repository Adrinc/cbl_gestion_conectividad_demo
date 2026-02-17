import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import '../../../functions/date_time_format.dart' as dtf;
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';
import '../../../helpers/audit_helpers.dart';

class AuditTable extends StatelessWidget {
  final List<AuditLog> logs;
  final DeviceProvider deviceProvider;
  final SubscriberProvider subscriberProvider;
  final String searchQuery;
  final String actionFilter;
  final Function(PlutoGridStateManager) onLoaded;

  const AuditTable({
    super.key,
    required this.logs,
    required this.deviceProvider,
    required this.subscriberProvider,
    required this.searchQuery,
    required this.actionFilter,
    required this.onLoaded,
  });

  void _showDetailsDialog(BuildContext context, AppTheme theme, AuditLog log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surface,
        title: Text(
          'Detalles de la Acción',
          style: TextStyle(color: theme.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: log.details!.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.key}:',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${entry.value}',
                      style: TextStyle(color: theme.textSecondary),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cerrar', style: TextStyle(color: theme.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    final List<PlutoColumn> columns = [
      PlutoColumn(
        title: 'Acción',
        field: 'action',
        type: PlutoColumnType.text(),
        width: 200,
        renderer: (ctx) {
          final log = ctx.row.cells['_object']!.value as AuditLog;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(
                  getActionIcon(log.action),
                  size: 16,
                  color: theme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    log.actionLabel,
                    style: TextStyle(
                      fontSize: 13,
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
      PlutoColumn(
        title: 'Dispositivo',
        field: 'device',
        type: PlutoColumnType.text(),
        width: 150,
        renderer: (ctx) {
          final device = ctx.cell.value as String;
          if (device == 'N/A') {
            return Center(
              child: Text(
                '-',
                style: TextStyle(color: theme.textDisabled),
              ),
            );
          }
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(Icons.router, size: 16, color: theme.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    device,
                    style: TextStyle(
                      fontSize: 13,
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
      PlutoColumn(
        title: 'Suscriptor',
        field: 'subscriber',
        type: PlutoColumnType.text(),
        width: 150,
        renderer: (ctx) {
          final subscriber = ctx.cell.value as String;
          if (subscriber == 'N/A') {
            return Center(
              child: Text(
                '-',
                style: TextStyle(color: theme.textDisabled),
              ),
            );
          }
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(Icons.person, size: 16, color: theme.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    subscriber,
                    style: TextStyle(
                      fontSize: 13,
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
      PlutoColumn(
        title: 'Realizado por',
        field: 'performedBy',
        type: PlutoColumnType.text(),
        width: 140,
        renderer: (ctx) {
          final performedBy = ctx.cell.value as String;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    performedBy.toLowerCase().contains('system')
                        ? Icons.settings_suggest
                        : Icons.admin_panel_settings,
                    size: 14,
                    color: theme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    performedBy,
                    style: TextStyle(
                      fontSize: 13,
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
      PlutoColumn(
        title: 'Fecha y Hora',
        field: 'timestamp',
        type: PlutoColumnType.text(),
        width: 280,
        renderer: (ctx) {
          final timestamp = ctx.cell.value as String;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(Icons.schedule, size: 16, color: theme.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    timestamp,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
      PlutoColumn(
        title: 'Detalles',
        field: 'details',
        type: PlutoColumnType.text(),
        width: 150,
        renderer: (ctx) {
          final log = ctx.row.cells['_object']!.value as AuditLog;
          if (log.details == null || log.details!.isEmpty) {
            return Center(
              child: Text(
                '-',
                style: TextStyle(color: theme.textSecondary),
              ),
            );
          }

          return Center(
            child: Container(
              constraints: const BoxConstraints(minWidth: 120),
              child: ElevatedButton.icon(
                onPressed: () => _showDetailsDialog(context, theme, log),
                icon: Icon(Icons.visibility, size: 16, color: theme.surface),
                label: Text(
                  'Ver Detalles',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.surface,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primary,
                  foregroundColor: theme.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ];

    final List<PlutoRow> rows = logs.map((log) {
      final device = log.deviceId != null
          ? deviceProvider.devices.firstWhere(
              (d) => d.id == log.deviceId,
              orElse: () => Device(
                id: '',
                serial: 'N/A',
                mac: '',
                model: '',
                type: '',
                firmware: '',
                locationId: '',
                status: '',
                latitude: 0,
                longitude: 0,
                signalStrength: 0,
                latency: 0,
                downloadSpeed: 0,
                uploadSpeed: 0,
                packetLoss: 0,
                bandwidthLimit: 0,
                uptimeSeconds: 0,
              ),
            )
          : null;

      final subscriber = log.subscriberId != null
          ? subscriberProvider.subscribers.firstWhere(
              (s) => s.id == log.subscriberId,
              orElse: () => Subscriber(
                id: '',
                name: 'N/A',
                email: '',
                accountStatus: '',
                servicePlan: '',
                bandwidthLimit: 0,
                deviceIds: [],
                createdAt: DateTime.now(),
              ),
            )
          : null;

      return PlutoRow(
        cells: {
          'action': PlutoCell(value: log.actionLabel),
          'device': PlutoCell(value: device?.serial ?? 'N/A'),
          'subscriber': PlutoCell(value: subscriber?.name ?? 'N/A'),
          'performedBy': PlutoCell(value: log.performedBy),
          'timestamp': PlutoCell(value: dtf.dateTimeFormat(log.timestamp)),
          'details': PlutoCell(value: log.details?.toString() ?? ''),
          '_object': PlutoCell(value: log),
        },
      );
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border),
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
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 350,
          child: PlutoGrid(
            key: ValueKey('audit_grid_${searchQuery}_$actionFilter'),
            columns: columns,
            rows: rows,
            onLoaded: (event) => onLoaded(event.stateManager),
            configuration: PlutoGridConfiguration(
              columnSize: const PlutoGridColumnSizeConfig(
                autoSizeMode: PlutoAutoSizeMode.scale,
                resizeMode: PlutoResizeMode.normal,
              ),
              style: PlutoGridStyleConfig(
                gridBackgroundColor: theme.surface,
                rowColor: theme.surface,
                activatedColor: theme.primary.withOpacity(0.1),
                gridBorderColor: theme.border,
                borderColor: theme.border,
                activatedBorderColor: theme.primary,
                columnTextStyle: TextStyle(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                cellTextStyle: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 13,
                ),
                rowHeight: 75,
                columnHeight: 50,
                enableRowColorAnimation: true,
                oddRowColor: theme.background,
                evenRowColor: theme.surface,
              ),
            ),
            createFooter: (stateManager) {
              stateManager.setPageSize(15, notify: false);
              return PlutoPagination(stateManager);
            },
          ),
        ),
      ),
    );
  }
}
