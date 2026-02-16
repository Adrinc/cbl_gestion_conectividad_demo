import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/subscriber_provider.dart';
import '../../theme/theme.dart';
import '../../helpers/constants.dart';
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
          // KPI Cards - Compact horizontal layout
          Container(
            padding: EdgeInsets.fromLTRB(0, 0, 0, isMobile ? 12 : 16),
            child: isMobile
                ? Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildCompactKPI(
                        title: 'Total',
                        value: totalSubscribers.toString(),
                        icon: Icons.people_outline,
                        color: theme.primary,
                        theme: theme,
                      ),
                      _buildCompactKPI(
                        title: 'Activos',
                        value: activeSubscribers.toString(),
                        icon: Icons.check_circle_outline,
                        color: theme.success,
                        subtitle:
                            '${totalSubscribers > 0 ? ((activeSubscribers / totalSubscribers * 100).toStringAsFixed(1)) : '0.0'}%',
                        theme: theme,
                      ),
                      _buildCompactKPI(
                        title: 'Suspendidos',
                        value: suspendedSubscribers.toString(),
                        icon: Icons.block,
                        color: theme.neutral,
                        subtitle:
                            '${totalSubscribers > 0 ? ((suspendedSubscribers / totalSubscribers * 100).toStringAsFixed(1)) : '0.0'}%',
                        theme: theme,
                      ),
                      _buildCompactKPI(
                        title: 'BW Total',
                        value: totalBandwidthAllocated >= 1000
                            ? '${(totalBandwidthAllocated / 1000).toStringAsFixed(1)} Gbps'
                            : '$totalBandwidthAllocated Mbps',
                        icon: Icons.speed,
                        color: theme.secondary,
                        theme: theme,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _buildCompactKPI(
                          title: 'Total Suscriptores',
                          value: totalSubscribers.toString(),
                          icon: Icons.people_outline,
                          color: theme.primary,
                          theme: theme,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildCompactKPI(
                          title: 'Activos',
                          value: activeSubscribers.toString(),
                          icon: Icons.check_circle_outline,
                          color: theme.success,
                          subtitle:
                              '${totalSubscribers > 0 ? ((activeSubscribers / totalSubscribers * 100).toStringAsFixed(1)) : '0.0'}%',
                          theme: theme,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildCompactKPI(
                          title: 'Suspendidos',
                          value: suspendedSubscribers.toString(),
                          icon: Icons.block,
                          color: theme.neutral,
                          subtitle:
                              '${totalSubscribers > 0 ? ((suspendedSubscribers / totalSubscribers * 100).toStringAsFixed(1)) : '0.0'}%',
                          theme: theme,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildCompactKPI(
                          title: 'BW Total Asignado',
                          value: totalBandwidthAllocated >= 1000
                              ? '${(totalBandwidthAllocated / 1000).toStringAsFixed(2)} Gbps'
                              : '$totalBandwidthAllocated Mbps',
                          icon: Icons.speed,
                          color: theme.secondary,
                          theme: theme,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),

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

  Widget _buildCompactKPI({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
    required AppTheme theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: theme.textPrimary.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
