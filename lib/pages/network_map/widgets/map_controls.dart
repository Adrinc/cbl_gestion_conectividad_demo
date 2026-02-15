import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/models/models.dart';

/// Controles del mapa: dropdown de ubicación, filtros de status, toggle heatmap
class MapControls extends StatelessWidget {
  final List<Location> locations;
  final String? selectedLocationId;
  final Function(String?) onLocationChanged;
  final Set<String> statusFilters;
  final Function(String) onStatusToggle;
  final bool showHeatmap;
  final Function(bool) onHeatmapToggle;

  const MapControls({
    super.key,
    required this.locations,
    this.selectedLocationId,
    required this.onLocationChanged,
    required this.statusFilters,
    required this.onStatusToggle,
    required this.showHeatmap,
    required this.onHeatmapToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 320,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF1E293B).withOpacity(0.95)
            : Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Location Dropdown
          Text(
            'Centrar en Ubicación',
            style: TextStyle(
              color: isDarkMode
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 280,
            child: DropdownButtonFormField<String>(
              value: selectedLocationId,
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDarkMode
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                filled: true,
                fillColor: isDarkMode
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF8FAFC),
              ),
              dropdownColor:
                  isDarkMode ? const Color(0xFF1E293B) : Colors.white,
              style: TextStyle(
                color: isDarkMode
                    ? const Color(0xFFF1F5F9)
                    : const Color(0xFF0F172A),
                fontSize: 14,
              ),
              items: [
                DropdownMenuItem<String>(
                  value: null,
                  child: Text(
                    'Vista General',
                    style: TextStyle(
                      color: isDarkMode
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ),
                ...locations.map((location) {
                  return DropdownMenuItem<String>(
                    value: location.id,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, size: 16),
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
              onChanged: onLocationChanged,
            ),
          ),

          const SizedBox(height: 16),

          // Status Filters
          Text(
            'Filtrar por Estado',
            style: TextStyle(
              color: isDarkMode
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                'Online',
                Icons.check_circle,
                const Color(0xFF059669),
                'online',
                isDarkMode,
              ),
              _buildFilterChip(
                'Offline',
                Icons.cancel,
                const Color(0xFFDC2626),
                'offline',
                isDarkMode,
              ),
              _buildFilterChip(
                'Degradado',
                Icons.warning,
                const Color(0xFFF59E0B),
                'degraded',
                isDarkMode,
              ),
              _buildFilterChip(
                'Suspendido',
                Icons.block,
                const Color(0xFF64748B),
                'suspended',
                isDarkMode,
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Heatmap Toggle
          Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mapa de Calor',
                      style: TextStyle(
                        color: isDarkMode
                            ? const Color(0xFFF1F5F9)
                            : const Color(0xFF0F172A),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Consumo de ancho de banda',
                      style: TextStyle(
                        color: isDarkMode
                            ? const Color(0xFF64748B)
                            : const Color(0xFF94A3B8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: showHeatmap,
                onChanged: onHeatmapToggle,
                activeColor: const Color(0xFF8B5CF6),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    IconData icon,
    Color color,
    String status,
    bool isDarkMode,
  ) {
    final isSelected = statusFilters.contains(status);

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: isSelected ? Colors.white : color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => onStatusToggle(status),
      selectedColor: color,
      backgroundColor:
          isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      side: BorderSide(color: color, width: 1),
      showCheckmark: false,
    );
  }
}
