import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';
import '../../helpers/constants.dart';
import 'widgets/qos_profile_card.dart';
import 'widgets/qos_profile_form.dart';
import 'widgets/qos_pluto_grid.dart';

/// QoS Page - Gestión de perfiles QoS y políticas de ancho de banda
///
/// Features:
/// - KPI cards (Total Profiles, Devices with QoS, Avg BW Usage)
/// - Profile cards (grid on desktop, list on mobile)
/// - Add Profile button
/// - Filters (tier, priority)
class QoSPage extends StatefulWidget {
  const QoSPage({super.key});

  @override
  State<QoSPage> createState() => _QoSPageState();
}

class _QoSPageState extends State<QoSPage> {
  String? _selectedTierFilter;
  String? _selectedPriorityFilter;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final qosProvider = context.watch<QoSProfileProvider>();
    final deviceWidth = MediaQuery.of(context).size.width;
    final isMobile = deviceWidth < mobileSize;

    // Filtered profiles
    List<QoSProfile> profiles = qosProvider.profiles;
    if (_selectedTierFilter != null && _selectedTierFilter != 'all') {
      profiles = profiles.where((p) => p.tier == _selectedTierFilter!).toList();
    }
    if (_selectedPriorityFilter != null && _selectedPriorityFilter != 'all') {
      profiles = profiles
          .where((p) => p.priority == _selectedPriorityFilter!)
          .toList();
    }

    // KPIs
    final totalProfiles = qosProvider.totalProfiles;
    final devicesWithQoS = qosProvider.devicesWithQoS;
    final totalBandwidthAssigned = qosProvider.totalBandwidthAssigned;
    final avgBwUsage = devicesWithQoS > 0
        ? (totalBandwidthAssigned / devicesWithQoS).toStringAsFixed(0)
        : '0';

    return Container(
      color: theme.background,
      width: double.infinity,
      height: double.infinity,
      child: isMobile
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI Cards (Mobile)
                  _buildKpiCard(
                    theme: theme,
                    icon: Icons.assignment,
                    label: 'Total Perfiles',
                    value: totalProfiles.toString(),
                    color: theme.primary,
                  ),
                  const SizedBox(height: 12),
                  _buildKpiCard(
                    theme: theme,
                    icon: Icons.devices,
                    label: 'Dispositivos con QoS',
                    value: devicesWithQoS.toString(),
                    color: theme.secondary,
                  ),
                  const SizedBox(height: 12),
                  _buildKpiCard(
                    theme: theme,
                    icon: Icons.speed,
                    label: 'Ancho de Banda Promedio',
                    value: '$avgBwUsage Mbps',
                    color: theme.accent,
                  ),

                  const SizedBox(height: 24),

                  // Action Bar + Filters
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => const QoSProfileForm(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Crear Perfil'),
                  ),

                  const SizedBox(height: 12),

                  // Tier Filter
                  Container(
                    decoration: BoxDecoration(
                      color: theme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: theme.border),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: DropdownButton<String>(
                      value: _selectedTierFilter,
                      hint: const Text('Tipo'),
                      underline: const SizedBox(),
                      borderRadius: BorderRadius.circular(8),
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(
                          value: 'all',
                          child: Text('Todos'),
                        ),
                        const DropdownMenuItem(
                          value: 'residential',
                          child: Text('Residencial'),
                        ),
                        const DropdownMenuItem(
                          value: 'business',
                          child: Text('Empresarial'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedTierFilter = value;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Priority Filter
                  Container(
                    decoration: BoxDecoration(
                      color: theme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: theme.border),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: DropdownButton<String>(
                      value: _selectedPriorityFilter,
                      hint: const Text('Prioridad'),
                      underline: const SizedBox(),
                      borderRadius: BorderRadius.circular(8),
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(
                          value: 'all',
                          child: Text('Todas'),
                        ),
                        const DropdownMenuItem(
                          value: 'low',
                          child: Text('Baja'),
                        ),
                        const DropdownMenuItem(
                          value: 'medium',
                          child: Text('Media'),
                        ),
                        const DropdownMenuItem(
                          value: 'high',
                          child: Text('Alta'),
                        ),
                        const DropdownMenuItem(
                          value: 'critical',
                          child: Text('Crítica'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedPriorityFilter = value;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Profile Cards
                  if (profiles.isEmpty)
                    _buildEmptyState(theme)
                  else
                    ...profiles.map((profile) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: QoSProfileCard(profile: profile),
                        )),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI Cards (Desktop)
                  Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          theme: theme,
                          icon: Icons.assignment,
                          label: 'Total Perfiles',
                          value: totalProfiles.toString(),
                          color: theme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme: theme,
                          icon: Icons.devices,
                          label: 'Dispositivos con QoS',
                          value: devicesWithQoS.toString(),
                          color: theme.secondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          theme: theme,
                          icon: Icons.speed,
                          label: 'Ancho de Banda Promedio',
                          value: '$avgBwUsage Mbps',
                          color: theme.accent,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Action Bar + Filters
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      // Add Profile Button
                      ElevatedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => const QoSProfileForm(),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text('Crear Perfil'),
                      ),

                      // Tier Filter
                      Container(
                        decoration: BoxDecoration(
                          color: theme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: theme.border),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: DropdownButton<String>(
                          value: _selectedTierFilter,
                          hint: const Text('Tipo'),
                          underline: const SizedBox(),
                          borderRadius: BorderRadius.circular(8),
                          items: [
                            const DropdownMenuItem(
                              value: 'all',
                              child: Text('Todos'),
                            ),
                            const DropdownMenuItem(
                              value: 'residential',
                              child: Text('Residencial'),
                            ),
                            const DropdownMenuItem(
                              value: 'business',
                              child: Text('Empresarial'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedTierFilter = value;
                            });
                          },
                        ),
                      ),

                      // Priority Filter
                      Container(
                        decoration: BoxDecoration(
                          color: theme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: theme.border),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: DropdownButton<String>(
                          value: _selectedPriorityFilter,
                          hint: const Text('Prioridad'),
                          underline: const SizedBox(),
                          borderRadius: BorderRadius.circular(8),
                          items: [
                            const DropdownMenuItem(
                              value: 'all',
                              child: Text('Todas'),
                            ),
                            const DropdownMenuItem(
                              value: 'low',
                              child: Text('Baja'),
                            ),
                            const DropdownMenuItem(
                              value: 'medium',
                              child: Text('Media'),
                            ),
                            const DropdownMenuItem(
                              value: 'high',
                              child: Text('Alta'),
                            ),
                            const DropdownMenuItem(
                              value: 'critical',
                              child: Text('Crítica'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedPriorityFilter = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // PlutoGrid - Expande para llenar espacio vertical restante
                  Expanded(
                    child: profiles.isEmpty
                        ? _buildEmptyState(theme)
                        : const QoSPlutoGrid(),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyState(AppTheme theme) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 80,
              color: theme.textSecondary.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No hay perfiles QoS',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Crea un perfil para empezar',
              style: TextStyle(
                fontSize: 14,
                color: theme.textSecondary.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required AppTheme theme,
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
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
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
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
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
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
}
