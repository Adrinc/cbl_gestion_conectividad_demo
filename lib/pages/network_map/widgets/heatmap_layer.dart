import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:uyfi_network_intelligence/models/models.dart';

/// Capa de mapa de calor (heatmap) que muestra consumo de ancho de banda
/// Los círculos se colorean según la intensidad del tráfico
class HeatmapLayer extends StatelessWidget {
  final List<Device> devices;
  final double maxBandwidth;

  const HeatmapLayer({
    super.key,
    required this.devices,
    this.maxBandwidth = 1000.0, // 1 Gbps como referencia máxima
  });

  @override
  Widget build(BuildContext context) {
    final onlineDevices = devices
        .where((device) => device.status.toLowerCase() == 'online')
        .toList();

    if (onlineDevices.isEmpty) {
      return const SizedBox.shrink();
    }

    return CircleLayer(
      circles: onlineDevices.map((device) {
        // Calcular intensidad basada en consumo total (download + upload)
        final totalBandwidth = device.downloadSpeed + device.uploadSpeed;
        final intensity = (totalBandwidth / maxBandwidth).clamp(0.0, 1.0);

        // Color y radio según intensidad
        final color = _getHeatmapColor(intensity);
        final radius = 40.0 + (intensity * 60.0); // 40-100px según intensidad

        return CircleMarker(
          point: LatLng(device.latitude, device.longitude),
          radius: radius,
          useRadiusInMeter: false,
          color: color.withOpacity(0.3),
          borderColor: color.withOpacity(0.6),
          borderStrokeWidth: 2,
        );
      }).toList(),
    );
  }

  Color _getHeatmapColor(double intensity) {
    // Gradiente verde → amarillo → naranja → rojo
    if (intensity < 0.25) {
      // Verde bajo (0-25%)
      return Color.lerp(
        const Color(0xFF10B981), // Green-500
        const Color(0xFF84CC16), // Lime-500
        intensity / 0.25,
      )!;
    } else if (intensity < 0.5) {
      // Amarillo medio (25-50%)
      return Color.lerp(
        const Color(0xFF84CC16), // Lime-500
        const Color(0xFFFBBF24), // Yellow-400
        (intensity - 0.25) / 0.25,
      )!;
    } else if (intensity < 0.75) {
      // Naranja alto (50-75%)
      return Color.lerp(
        const Color(0xFFFBBF24), // Yellow-400
        const Color(0xFFF97316), // Orange-500
        (intensity - 0.5) / 0.25,
      )!;
    } else {
      // Rojo crítico (75-100%)
      return Color.lerp(
        const Color(0xFFF97316), // Orange-500
        const Color(0xFFEF4444), // Red-500
        (intensity - 0.75) / 0.25,
      )!;
    }
  }
}

/// Leyenda del heatmap para mostrar en el mapa
class HeatmapLegend extends StatelessWidget {
  const HeatmapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF1E293B).withOpacity(0.95)
            : Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.gradient,
                size: 16,
                color: Color(0xFF8B5CF6),
              ),
              const SizedBox(width: 8),
              Text(
                'Consumo de Ancho de Banda',
                style: TextStyle(
                  color: isDarkMode
                      ? const Color(0xFFF1F5F9)
                      : const Color(0xFF0F172A),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildLegendItem(
            'Bajo (<250 Mbps)',
            const Color(0xFF10B981),
            isDarkMode,
          ),
          const SizedBox(height: 6),
          _buildLegendItem(
            'Medio (250-500 Mbps)',
            const Color(0xFFFBBF24),
            isDarkMode,
          ),
          const SizedBox(height: 6),
          _buildLegendItem(
            'Alto (500-750 Mbps)',
            const Color(0xFFF97316),
            isDarkMode,
          ),
          const SizedBox(height: 6),
          _buildLegendItem(
            'Crítico (>750 Mbps)',
            const Color(0xFFEF4444),
            isDarkMode,
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, bool isDarkMode) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            border: Border.all(color: color, width: 2),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            color:
                isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
