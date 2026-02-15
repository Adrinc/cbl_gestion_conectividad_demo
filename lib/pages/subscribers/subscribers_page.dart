import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/subscriber_provider.dart';
import '../../theme/theme.dart';
import '../../helpers/constants.dart';
import '../../widgets/kpi_card.dart';
import 'widgets/subscriber_form.dart';
import 'widgets/subscriber_pluto_grid.dart';
import 'widgets/subscriber_mobile_card.dart';

/// SubscribersPage - Página de gestión de suscriptores/clientes
///
/// KPIs:
/// - Total Subscribers
/// - Active Subscribers
/// - Suspended Subscribers
/// - Total BW Allocated (suma de todos los límites)
///
/// Desktop: PlutoGrid con paginación (20 rows/page)
/// Mobile: Cards con suscriptores
class SubscribersPage extends StatefulWidget {
  const SubscribersPage({super.key});

  @override
  State<SubscribersPage> createState() => _SubscribersPageState();
}

class _SubscribersPageState extends State<SubscribersPage> {
  String _selectedStatusFilter = 'all'; // all, active, suspended, limited

  void _showAddSubscriberDialog() {
    showDialog(
      context: context,
      builder: (context) => const SubscriberFormDialog(),
    );
  }

  Widget _buildMobileCardList(
    List<Subscriber> subscribers,
    AppTheme theme,
  ) {
    // Aplicar filtros
    List<Subscriber> filteredSubscribers = subscribers;

    if (_selectedStatusFilter != 'all') {
      filteredSubscribers = subscribers
          .where((s) => s.accountStatus.toLowerCase() == _selectedStatusFilter)
          .toList();
    }

    if (filteredSubscribers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: theme.textDisabled),
            const SizedBox(height: 16),
            Text(
              'No se encontraron suscriptores',
              style: TextStyle(
                color: theme.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredSubscribers.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SubscriberMobileCard(
            subscriber: filteredSubscribers[index],
          ),
        );
      },
    );
  }

  Widget _buildMobileFilterDropdown(
    String label,
    String value,
    List<Map<String, String>> options,
    Function(String?) onChanged,
    AppTheme theme,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.border),
        ),
        filled: true,
        fillColor: theme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: options.map((opt) {
        return DropdownMenuItem<String>(
          value: opt['value'],
          child: Text(opt['label']!),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final subscriberProvider = context.watch<SubscriberProvider>();

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= mobileSize;

    // KPI Calculations
    final totalSubscribers = subscriberProvider.totalSubscribers;
    final activeSubscribers = subscriberProvider.activeSubscribers;
    final suspendedSubscribers = subscriberProvider.suspendedSubscribers;
    final totalBandwidthAllocated = subscriberProvider.totalBandwidthAllocated;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // KPI Cards
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              KPICard(
                title: 'Total Suscriptores',
                value: totalSubscribers.toString(),
                icon: Icons.people_outline,
                color: theme.primary,
                trend: null,
              ),
              KPICard(
                title: 'Activos',
                value:
                    '$activeSubscribers (${totalSubscribers > 0 ? ((activeSubscribers / totalSubscribers * 100).toStringAsFixed(1)) : '0.0'}%)',
                icon: Icons.check_circle_outline,
                color: theme.success,
                trend: null,
              ),
              KPICard(
                title: 'Suspendidos',
                value:
                    '$suspendedSubscribers (${totalSubscribers > 0 ? ((suspendedSubscribers / totalSubscribers * 100).toStringAsFixed(1)) : '0.0'}%)',
                icon: Icons.block,
                color: theme.neutral,
                trend: null,
              ),
              KPICard(
                title: 'BW Total Asignado',
                value: totalBandwidthAllocated >= 1000
                    ? '${(totalBandwidthAllocated / 1000).toStringAsFixed(2)} Gbps'
                    : '$totalBandwidthAllocated Mbps',
                icon: Icons.speed,
                color: theme.secondary,
                trend: null,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Action Bar
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _showAddSubscriberDialog,
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text('Agregar Suscriptor'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const Spacer(),
              if (!isMobile)
                OutlinedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Exportar CSV'),
                        content: const Text(
                          'En una aplicación real, esta función exportaría los datos de suscriptores a un archivo CSV.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Entendido'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.file_download, size: 18),
                  label: const Text('Exportar CSV'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.secondary,
                    side: BorderSide(color: theme.secondary),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Mobile Filters
          if (isMobile)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildMobileFilterDropdown(
                      'Estado',
                      _selectedStatusFilter,
                      [
                        {'value': 'all', 'label': 'Todos'},
                        {'value': 'active', 'label': 'Activos'},
                        {'value': 'suspended', 'label': 'Suspendidos'},
                        {'value': 'limited', 'label': 'Limitados'},
                      ],
                      (value) {
                        setState(() => _selectedStatusFilter = value ?? 'all');
                      },
                      theme,
                    ),
                  ),
                ],
              ),
            ),

          // Table/Cards
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isMobile ? 0 : 16),
              child: isMobile
                  ? _buildMobileCardList(
                      subscriberProvider.subscribers,
                      theme,
                    )
                  : const SubscriberPlutoGrid(),
            ),
          ),
        ],
      ),
    );
  }
}
