import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:provider/provider.dart';
import '../../helpers/constants.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import 'widgets/action_filter_dropdown.dart';
import 'widgets/audit_kpi_card.dart';
import 'widgets/audit_mobile_card.dart';
import 'widgets/audit_table.dart';
import 'widgets/date_range_button.dart';
import 'widgets/date_range_picker_dialog.dart' as custom_picker;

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

    await showDialog(
      context: context,
      builder: (context) => custom_picker.DateRangePickerDialog(
        initialDateRange: auditProvider.dateRangeFilter ??
            DateTimeRange(
              start: DateTime.now().subtract(const Duration(days: 30)),
              end: DateTime.now(),
            ),
        onDateRangeSelected: (range) {
          auditProvider.setDateRangeFilter(range);
        },
      ),
    );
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
            // KPI Cards
            isMobile
                ? Column(
                    children: [
                      AuditKpiCard(
                        label: 'Acciones Recientes (24h)',
                        value: auditProvider.recentActions.toString(),
                        icon: Icons.history,
                        iconColor: theme.primary,
                      ),
                      const SizedBox(height: 12),
                      AuditKpiCard(
                        label: 'Total de Registros',
                        value: auditProvider.totalActions.toString(),
                        icon: Icons.list_alt,
                        iconColor: theme.secondary,
                      ),
                      const SizedBox(height: 12),
                      AuditKpiCard(
                        label: 'Acción Más Frecuente',
                        value: auditProvider.mostFrequentAction,
                        icon: Icons.trending_up,
                        iconColor: theme.accent,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: AuditKpiCard(
                          label: 'Acciones Recientes (24h)',
                          value: auditProvider.recentActions.toString(),
                          icon: Icons.history,
                          iconColor: theme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AuditKpiCard(
                          label: 'Total de Registros',
                          value: auditProvider.totalActions.toString(),
                          icon: Icons.list_alt,
                          iconColor: theme.secondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AuditKpiCard(
                          label: 'Acción Más Frecuente',
                          value: auditProvider.mostFrequentAction,
                          icon: Icons.trending_up,
                          iconColor: theme.accent,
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
                ActionFilterDropdown(
                  onChanged: (value) {
                    if (value != null) {
                      auditProvider.setActionFilter(value);
                    }
                  },
                ),

                // Date Range Picker
                DateRangeButton(
                  dateRange: auditProvider.dateRangeFilter,
                  onTap: () => _selectDateRange(context),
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
                children: filteredLogs.map((AuditLog log) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: AuditMobileCard(
                      log: log,
                      deviceProvider: deviceProvider,
                      subscriberProvider: subscriberProvider,
                    ),
                  );
                }).toList(),
              )
            else
              AuditTable(
                logs: filteredLogs,
                deviceProvider: deviceProvider,
                subscriberProvider: subscriberProvider,
                searchQuery: _searchQuery,
                actionFilter: auditProvider.actionFilter,
                onLoaded: (manager) {
                  stateManager = manager;
                },
              ),
          ],
        ),
      ),
    );
  }
}
