import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/models/models.dart';
import 'package:uyfi_network_intelligence/theme/theme.dart';
import 'package:uyfi_network_intelligence/helpers/constants.dart';

/// Panel de control unificado que combina KPIs y controles del mapa
/// Puede alternar entre ambas funcionalidades y minimizarse
class UnifiedControlPanel extends StatefulWidget {
  final int totalDevices;
  final int onlineDevices;
  final int offlineDevices;
  final int degradedDevices;
  final int activeAlerts;
  final double networkHealth;
  final List<Location> locations;
  final String? selectedLocationId;
  final Function(String?) onLocationChanged;
  final Set<String> statusFilters;
  final Function(String) onStatusToggle;
  final bool showHeatmap;
  final Function(bool) onHeatmapToggle;

  const UnifiedControlPanel({
    super.key,
    required this.totalDevices,
    required this.onlineDevices,
    required this.offlineDevices,
    required this.degradedDevices,
    required this.activeAlerts,
    required this.networkHealth,
    required this.locations,
    required this.selectedLocationId,
    required this.onLocationChanged,
    required this.statusFilters,
    required this.onStatusToggle,
    required this.showHeatmap,
    required this.onHeatmapToggle,
  });

  @override
  State<UnifiedControlPanel> createState() => _UnifiedControlPanelState();
}

class _UnifiedControlPanelState extends State<UnifiedControlPanel> {
  bool _isMinimized = false;
  int _selectedTab = 0; // 0 = KPIs, 1 = Controls
  bool _isFirstLoad = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // En móviles, iniciar minimizado
    if (_isFirstLoad) {
      final screenWidth = MediaQuery.of(context).size.width;
      if (screenWidth <= mobileSize) {
        setState(() {
          _isMinimized = true;
        });
      }
      _isFirstLoad = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      width: _isMinimized ? 80 : 340,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height - 100,
      ),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: theme.textPrimary.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child:
          _isMinimized ? _buildMinimizedView(theme) : _buildExpandedView(theme),
    );
  }

  Widget _buildMinimizedView(AppTheme theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header minimizado
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.primary.withOpacity(0.05),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Center(
            child: Column(
              children: [
                Icon(
                  _selectedTab == 0
                      ? Icons.dashboard_outlined
                      : Icons.tune_outlined,
                  color: theme.primary,
                  size: 24,
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getHealthColor(widget.networkHealth, theme)
                        .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${widget.networkHealth.toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: _getHealthColor(widget.networkHealth, theme),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Botón de expandir
        IconButton(
          icon: Icon(Icons.chevron_right, color: theme.primary),
          onPressed: () {
            setState(() {
              _isMinimized = false;
            });
          },
          tooltip: 'Expandir panel',
        ),
      ],
    );
  }

  Widget _buildExpandedView(AppTheme theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header con tabs y botón minimizar
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.primary.withOpacity(0.05),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Row(
            children: [
              // Tabs
              Expanded(
                child: Row(
                  children: [
                    _buildTabButton(
                      icon: Icons.dashboard_outlined,
                      label: 'Estado',
                      isSelected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                      theme: theme,
                    ),
                    const SizedBox(width: 8),
                    _buildTabButton(
                      icon: Icons.tune_outlined,
                      label: 'Controles',
                      isSelected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1),
                      theme: theme,
                    ),
                  ],
                ),
              ),
              // Botón minimizar
              IconButton(
                icon: Icon(Icons.chevron_left,
                    color: theme.textSecondary, size: 20),
                onPressed: () {
                  setState(() {
                    _isMinimized = true;
                  });
                },
                tooltip: 'Minimizar panel',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),

        // Contenido según tab seleccionado
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _selectedTab == 0
                ? _buildKPIContent(theme)
                : _buildControlsContent(theme),
          ),
        ),
      ],
    );
  }

  Widget _buildTabButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required AppTheme theme,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? theme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : theme.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : theme.textSecondary,
                    fontSize: 13,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKPIContent(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Network Health Score
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _getHealthColor(widget.networkHealth, theme).withOpacity(0.15),
                _getHealthColor(widget.networkHealth, theme).withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  _getHealthColor(widget.networkHealth, theme).withOpacity(0.3),
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.analytics_outlined,
                    color: _getHealthColor(widget.networkHealth, theme),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Salud de Red',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${widget.networkHealth.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: _getHealthColor(widget.networkHealth, theme),
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _getHealthLabel(widget.networkHealth),
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Dispositivos CPE
        _buildKPICard(
          icon: Icons.router_outlined,
          label: 'Dispositivos CPE',
          value: widget.totalDevices.toString(),
          color: theme.primary,
          theme: theme,
        ),

        const SizedBox(height: 12),

        // En Línea
        _buildKPICard(
          icon: Icons.check_circle_outline,
          label: 'En Línea',
          value: widget.onlineDevices.toString(),
          color: theme.success,
          theme: theme,
        ),

        const SizedBox(height: 12),

        // Fuera de Línea
        _buildKPICard(
          icon: Icons.cancel_outlined,
          label: 'Fuera de Línea',
          value: widget.offlineDevices.toString(),
          color: theme.error,
          theme: theme,
        ),

        const SizedBox(height: 12),

        // Degradados
        _buildKPICard(
          icon: Icons.warning_amber_outlined,
          label: 'Degradados',
          value: widget.degradedDevices.toString(),
          color: theme.warning,
          theme: theme,
        ),

        const SizedBox(height: 12),

        // Alertas Activas
        _buildKPICard(
          icon: Icons.notifications_active_outlined,
          label: 'Alertas Activas',
          value: widget.activeAlerts.toString(),
          color: theme.accent,
          theme: theme,
        ),
      ],
    );
  }

  Widget _buildKPICard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required AppTheme theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsContent(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Centrar en Ubicación
        Text(
          'Centrar en Ubicación',
          style: TextStyle(
            color: theme.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: theme.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String?>(
              value: widget.selectedLocationId,
              isExpanded: true,
              hint: Text(
                'Vista General',
                style: TextStyle(color: theme.textSecondary, fontSize: 14),
              ),
              icon: Icon(Icons.arrow_drop_down, color: theme.textSecondary),
              dropdownColor: theme.surface,
              style: TextStyle(color: theme.textPrimary, fontSize: 14),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Icon(Icons.public, size: 16, color: theme.primary),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'Vista General',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                ...widget.locations.map((location) {
                  return DropdownMenuItem<String?>(
                    value: location.id,
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Icon(Icons.location_on,
                            size: 16, color: theme.secondary),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            location.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
              onChanged: widget.onLocationChanged,
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Filtrar por Estado
        Text(
          'Filtrar por Estado',
          style: TextStyle(
            color: theme.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),

        // Botones de filtro de estado
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip(
              label: 'Online',
              icon: Icons.check_circle,
              color: theme.success,
              isSelected: widget.statusFilters.contains('online'),
              onTap: () => widget.onStatusToggle('online'),
              theme: theme,
            ),
            _buildFilterChip(
              label: 'Offline',
              icon: Icons.cancel,
              color: theme.error,
              isSelected: widget.statusFilters.contains('offline'),
              onTap: () => widget.onStatusToggle('offline'),
              theme: theme,
            ),
            _buildFilterChip(
              label: 'Degradado',
              icon: Icons.warning,
              color: theme.warning,
              isSelected: widget.statusFilters.contains('degraded'),
              onTap: () => widget.onStatusToggle('degraded'),
              theme: theme,
            ),
            _buildFilterChip(
              label: 'Suspendido',
              icon: Icons.block,
              color: theme.neutral,
              isSelected: widget.statusFilters.contains('suspended'),
              onTap: () => widget.onStatusToggle('suspended'),
              theme: theme,
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Mapa de Calor
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.accent.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: theme.accent.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(Icons.thermostat_outlined, color: theme.accent, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mapa de Calor',
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Consumo de ancho de banda',
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: widget.showHeatmap,
                onChanged: widget.onHeatmapToggle,
                activeColor: theme.accent,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
    required AppTheme theme,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : theme.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : theme.border,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? color : theme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : theme.textSecondary,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getHealthColor(double health, AppTheme theme) {
    if (health >= 90) return theme.success;
    if (health >= 70) return theme.warning;
    return theme.error;
  }

  String _getHealthLabel(double health) {
    if (health >= 90) return 'Excelente';
    if (health >= 70) return 'Buena';
    if (health >= 50) return 'Regular';
    return 'Crítica';
  }
}
