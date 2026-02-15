import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:provider/provider.dart';
import '../../functions/date_time_format.dart' as dtf;
import '../../helpers/constants.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';

class AuditPage extends StatefulWidget {
  const AuditPage({super.key});

  @override
  State<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends State<AuditPage> {
  PlutoGridStateManager? stateManager;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final auditProvider = context.read<AuditProvider>();

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 90)),
      lastDate: DateTime.now(),
      initialDateRange: auditProvider.dateRangeFilter,
      builder: (context, child) {
        final theme = AppTheme.of(context);
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: theme.primary,
              secondary: theme.secondary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      auditProvider.setDateRangeFilter(picked);
    }
  }

  List<AuditLog> _getFilteredLogs(AuditProvider auditProvider) {
    var logs = auditProvider.filteredAuditLogs;

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      logs = logs.where((log) {
        return log.actionLabel.toLowerCase().contains(query) ||
            log.performedBy.toLowerCase().contains(query) ||
            (log.deviceId?.toLowerCase().contains(query) ?? false) ||
            (log.subscriberId?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return logs;
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final auditProvider = context.watch<AuditProvider>();
    final deviceProvider = context.watch<DeviceProvider>();
    final subscriberProvider = context.watch<SubscriberProvider>();
    final deviceWidth = MediaQuery.of(context).size.width;
    final isMobile = deviceWidth <= mobileSize;

    final filteredLogs = _getFilteredLogs(auditProvider);

    return Scaffold(
      backgroundColor: theme.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Registro de Auditoría',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: theme.textPrimary,
              ),
            ),

            const SizedBox(height: 24),

            // KPI Cards
            isMobile
                ? Column(
                    children: [
                      _buildKpiCard(
                        theme,
                        'Acciones Recientes (24h)',
                        auditProvider.recentActions.toString(),
                        Icons.history,
                        theme.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildKpiCard(
                        theme,
                        'Total de Registros',
                        auditProvider.totalActions.toString(),
                        Icons.list_alt,
                        theme.secondary,
                      ),
                      const SizedBox(height: 12),
                      _buildKpiCard(
                        theme,
                        'Acción Más Frecuente',
                        auditProvider.mostFrequentAction,
                        Icons.trending_up,
                        theme.accent,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          theme,
                          'Acciones Recientes (24h)',
                          auditProvider.recentActions.toString(),
                          Icons.history,
                          theme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme,
                          'Total de Registros',
                          auditProvider.totalActions.toString(),
                          Icons.list_alt,
                          theme.secondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme,
                          'Acción Más Frecuente',
                          auditProvider.mostFrequentAction,
                          Icons.trending_up,
                          theme.accent,
                        ),
                      ),
                    ],
                  ),

            const SizedBox(height: 24),

            // Search and Filters
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // Search
                SizedBox(
                  width: isMobile ? double.infinity : 300,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar en registros...',
                      hintStyle: TextStyle(color: theme.textSecondary),
                      prefixIcon: Icon(Icons.search, color: theme.primary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon:
                                  Icon(Icons.clear, color: theme.textSecondary),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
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
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: theme.primary, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    style: TextStyle(color: theme.textPrimary),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),

                // Action Filter
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: theme.surface,
                    border: Border.all(color: theme.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButton<String>(
                    value: auditProvider.actionFilter,
                    underline: const SizedBox(),
                    icon: Icon(Icons.arrow_drop_down, color: theme.primary),
                    dropdownColor: theme.surface,
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(
                          'Todas las acciones',
                          style: TextStyle(color: theme.textPrimary),
                        ),
                      ),
                      ...auditProvider.uniqueActions.map((action) {
                        final dummyLog = AuditLog(
                          id: '',
                          action: action,
                          performedBy: '',
                          timestamp: DateTime.now(),
                        );
                        return DropdownMenuItem(
                          value: action,
                          child: Text(
                            dummyLog.actionLabel,
                            style: TextStyle(color: theme.textPrimary),
                          ),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        auditProvider.setActionFilter(value);
                      }
                    },
                  ),
                ),

                // Date Range Picker
                OutlinedButton.icon(
                  onPressed: () => _selectDateRange(context),
                  icon: Icon(Icons.date_range, color: theme.primary, size: 18),
                  label: Text(
                    auditProvider.dateRangeFilter != null
                        ? '${auditProvider.dateRangeFilter!.start.day}/${auditProvider.dateRangeFilter!.start.month} - ${auditProvider.dateRangeFilter!.end.day}/${auditProvider.dateRangeFilter!.end.month}'
                        : 'Rango de Fechas',
                    style: TextStyle(color: theme.textPrimary),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: theme.surface,
                    side: BorderSide(color: theme.border),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),

                // Clear Filters
                if (auditProvider.actionFilter != 'all' ||
                    auditProvider.dateRangeFilter != null ||
                    _searchQuery.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () {
                      auditProvider.clearFilters();
                      setState(() {
                        _searchController.clear();
                        _searchQuery = '';
                      });
                    },
                    icon: Icon(Icons.clear_all, color: theme.error, size: 18),
                    label: Text(
                      'Limpiar Filtros',
                      style: TextStyle(color: theme.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: theme.error),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 24),

            // Audit Logs List
            if (filteredLogs.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(48.0),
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
                        'No se encontraron registros',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: theme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Intenta ajustar los filtros de búsqueda',
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (isMobile)
              Column(
                children: filteredLogs.map((log) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildAuditCard(
                      theme,
                      log,
                      deviceProvider,
                      subscriberProvider,
                    ),
                  );
                }).toList(),
              )
            else
              _buildAuditTable(
                theme,
                filteredLogs,
                deviceProvider,
                subscriberProvider,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(
    AppTheme theme,
    String label,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditCard(
    AppTheme theme,
    AuditLog log,
    DeviceProvider deviceProvider,
    SubscriberProvider subscriberProvider,
  ) {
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

    return ExpansionTile(
      tilePadding: const EdgeInsets.all(16),
      backgroundColor: theme.surface,
      collapsedBackgroundColor: theme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.border),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.border),
      ),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          _getActionIcon(log.action),
          color: theme.primary,
          size: 20,
        ),
      ),
      title: Text(
        log.actionLabel,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: theme.textPrimary,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            'Por ${log.performedBy} • ${log.getTimeElapsed()}',
            style: TextStyle(
              fontSize: 12,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.background,
            border: Border(
              top: BorderSide(color: theme.border, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (device != null)
                _buildDetailRow(
                  theme,
                  'Dispositivo',
                  device.serial,
                  Icons.router,
                ),
              if (subscriber != null)
                _buildDetailRow(
                  theme,
                  'Suscriptor',
                  subscriber.name,
                  Icons.person,
                ),
              _buildDetailRow(
                theme,
                'Fecha/Hora',
                dtf.dateTimeFormat(log.timestamp),
                Icons.access_time,
              ),
              if (log.details != null && log.details!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Detalles:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: log.details!.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '${entry.key}: ${entry.value}',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAuditTable(
    AppTheme theme,
    List<AuditLog> logs,
    DeviceProvider deviceProvider,
    SubscriberProvider subscriberProvider,
  ) {
    final List<PlutoColumn> columns = [
      PlutoColumn(
        title: 'Acción',
        field: 'action',
        type: PlutoColumnType.text(),
        width: 200,
        renderer: (ctx) {
          final action = ctx.cell.value as String;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(
                  _getActionIcon(action),
                  size: 16,
                  color: theme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    action,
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
      ),
      PlutoColumn(
        title: 'Suscriptor',
        field: 'subscriber',
        type: PlutoColumnType.text(),
        width: 150,
      ),
      PlutoColumn(
        title: 'Realizado por',
        field: 'performedBy',
        type: PlutoColumnType.text(),
        width: 120,
      ),
      PlutoColumn(
        title: 'Fecha/Hora',
        field: 'timestamp',
        type: PlutoColumnType.text(),
        width: 180,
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
            child: TextButton.icon(
              onPressed: () => _showDetailsDialog(theme, log),
              icon: Icon(Icons.info_outline, size: 16, color: theme.primary),
              label: Text(
                'Ver Detalles',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.primary,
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
          height: 600,
          child: PlutoGrid(
            columns: columns,
            rows: rows,
            onLoaded: (event) {
              stateManager = event.stateManager;
            },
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
                rowHeight: 50,
                columnHeight: 50,
                enableRowColorAnimation: true,
                oddRowColor: theme.background,
                evenRowColor: theme.surface,
              ),
            ),
            createFooter: (stateManager) {
              stateManager.setPageSize(20, notify: false);
              return PlutoPagination(stateManager);
            },
          ),
        ),
      ),
    );
  }

  void _showDetailsDialog(AppTheme theme, AuditLog log) {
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

  Widget _buildDetailRow(
    AppTheme theme,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.textSecondary),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: theme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'device_suspended':
        return Icons.block;
      case 'device_reactivated':
        return Icons.check_circle;
      case 'device_rebooted':
        return Icons.refresh;
      case 'qos_changed':
        return Icons.speed;
      case 'bandwidth_limited':
        return Icons.network_check;
      case 'subscriber_created':
        return Icons.person_add;
      case 'subscriber_updated':
        return Icons.person;
      case 'alert_resolved':
        return Icons.notification_important;
      case 'device_assigned':
        return Icons.link;
      case 'device_unassigned':
        return Icons.link_off;
      case 'firmware_updated':
        return Icons.system_update;
      default:
        return Icons.settings;
    }
  }
}
