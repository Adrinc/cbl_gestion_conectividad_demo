import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:uyfi_network_intelligence/models/models.dart';
import 'dart:math' as math;

/// Sistema de clustering para markers de dispositivos
/// Agrupa markers cercanos cuando el zoom está alejado
class DeviceClusterLayer extends StatelessWidget {
  final List<Device> devices;
  final double currentZoom;
  final Function(Device) onDeviceTap;
  final Function(List<Device>, LatLng) onClusterTap;

  // Threshold de zoom para mostrar clusters vs markers individuales
  static const double _clusterZoomThreshold = 9.0;
  
  // Radio en pixels para agrupar markers en clusters
  static const double _clusterRadius = 80.0;

  const DeviceClusterLayer({
    super.key,
    required this.devices,
    required this.currentZoom,
    required this.onDeviceTap,
    required this.onClusterTap,
  });

  @override
  Widget build(BuildContext context) {
    // Si el zoom es alto, mostrar markers individuales
    if (currentZoom >= _clusterZoomThreshold) {
      return MarkerLayer(
        markers: devices.map((device) {
          return Marker(
            point: LatLng(device.latitude, device.longitude),
            width: 48,
            height: 48,
            child: GestureDetector(
              onTap: () => onDeviceTap(device),
              child: _buildIndividualMarker(device),
            ),
          );
        }).toList(),
      );
    }

    // Si el zoom es bajo, mostrar clusters
    final clusters = _createClusters(devices);
    
    return MarkerLayer(
      markers: clusters.map((cluster) {
        if (cluster.devices.length == 1) {
          // Si el cluster tiene solo 1 device, mostrar como marker individual
          final device = cluster.devices.first;
          return Marker(
            point: cluster.center,
            width: 48,
            height: 48,
            child: GestureDetector(
              onTap: () => onDeviceTap(device),
              child: _buildIndividualMarker(device),
            ),
          );
        } else {
          // Mostrar cluster
          return Marker(
            point: cluster.center,
            width: 70,
            height: 70,
            child: GestureDetector(
              onTap: () => onClusterTap(cluster.devices, cluster.center),
              child: _buildClusterMarker(cluster),
            ),
          );
        }
      }).toList(),
    );
  }

  /// Construir marker individual con diseño mejorado
  Widget _buildIndividualMarker(Device device) {
    final status = device.status.toLowerCase();
    final markerColor = _getStatusColor(status);
    final icon = _getDeviceIcon(device.model);
    
    return Stack(
      alignment: Alignment.center,
      children: [
        // Halo exterior (glow effect)
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: markerColor.withOpacity(0.2),
            boxShadow: [
              BoxShadow(
                color: markerColor.withOpacity(0.4),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
        // Círculo principal
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(
              color: markerColor,
              width: 3,
            ),
          ),
          child: Icon(
            icon,
            color: markerColor,
            size: 18,
          ),
        ),
        // Indicador de status (punto pequeño)
        if (status == 'online')
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: markerColor,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Construir marker de cluster con contador
  Widget _buildClusterMarker(_DeviceCluster cluster) {
    final statusCounts = _getStatusCounts(cluster.devices);
    final dominantColor = _getDominantStatusColor(statusCounts);
    final totalDevices = cluster.devices.length;
    
    return Stack(
      alignment: Alignment.center,
      children: [
        // Anillo exterior animado
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: dominantColor.withOpacity(0.3),
              width: 2,
            ),
          ),
        ),
        // Círculo principal del cluster
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                dominantColor.withOpacity(0.9),
                dominantColor,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: dominantColor.withOpacity(0.5),
                blurRadius: 15,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Número de dispositivos
              Text(
                totalDevices.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
              // Mini indicador de status
              if (statusCounts.length > 1)
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: _buildStatusIndicators(statusCounts),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Construir mini indicadores de status en clusters
  List<Widget> _buildStatusIndicators(Map<String, int> statusCounts) {
    final indicators = <Widget>[];
    
    // Mostrar máximo 3 status diferentes
    final sortedStatuses = statusCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    for (var i = 0; i < math.min(3, sortedStatuses.length); i++) {
      final status = sortedStatuses[i].key;
      final color = _getStatusColor(status);
      
      indicators.add(
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(
              color: Colors.white,
              width: 1,
            ),
          ),
        ),
      );
    }
    
    return indicators;
  }

  /// Crear clusters de dispositivos basados en proximidad
  List<_DeviceCluster> _createClusters(List<Device> devices) {
    if (devices.isEmpty) return [];
    
    final clusters = <_DeviceCluster>[];
    final processed = <String>{};
    
    for (final device in devices) {
      if (processed.contains(device.id)) continue;
      
      final point = LatLng(device.latitude, device.longitude);
      final nearbyDevices = <Device>[device];
      processed.add(device.id);
      
      // Buscar dispositivos cercanos
      for (final other in devices) {
        if (processed.contains(other.id)) continue;
        
        final otherPoint = LatLng(other.latitude, other.longitude);
        final distance = _calculateDistance(point, otherPoint);
        
        // Si está dentro del radio de clustering (ajustado por zoom)
        if (distance < _getClusterRadiusForZoom()) {
          nearbyDevices.add(other);
          processed.add(other.id);
        }
      }
      
      // Calcular centro del cluster
      final centerLat = nearbyDevices.map((d) => d.latitude).reduce((a, b) => a + b) / nearbyDevices.length;
      final centerLng = nearbyDevices.map((d) => d.longitude).reduce((a, b) => a + b) / nearbyDevices.length;
      
      clusters.add(_DeviceCluster(
        devices: nearbyDevices,
        center: LatLng(centerLat, centerLng),
      ));
    }
    
    return clusters;
  }

  /// Calcular distancia entre dos puntos (aproximación simple)
  double _calculateDistance(LatLng point1, LatLng point2) {
    final lat1 = point1.latitude;
    final lng1 = point1.longitude;
    final lat2 = point2.latitude;
    final lng2 = point2.longitude;
    
    // Usar aproximación simple para distancias cortas
    final latDiff = (lat2 - lat1).abs();
    final lngDiff = (lng2 - lng1).abs();
    
    return math.sqrt(latDiff * latDiff + lngDiff * lngDiff);
  }

  /// Obtener radio de clustering ajustado por zoom
  double _getClusterRadiusForZoom() {
    // A menor zoom, mayor radio de clustering
    final zoomFactor = math.max(1, _clusterZoomThreshold - currentZoom);
    return 0.1 * zoomFactor; // Radio en grados lat/lng
  }

  /// Obtener conteos de status en un grupo de devices
  Map<String, int> _getStatusCounts(List<Device> devices) {
    final counts = <String, int>{};
    for (final device in devices) {
      final status = device.status.toLowerCase();
      counts[status] = (counts[status] ?? 0) + 1;
    }
    return counts;
  }

  /// Obtener color dominante basado en conteos de status
  Color _getDominantStatusColor(Map<String, int> statusCounts) {
    if (statusCounts.isEmpty) return const Color(0xFF64748B);
    
    // Prioridad: offline > degraded > suspended > online
    if (statusCounts.containsKey('offline') && statusCounts['offline']! > 0) {
      return const Color(0xFFEF4444); // Red más suave
    }
    if (statusCounts.containsKey('degraded') && statusCounts['degraded']! > 0) {
      return const Color(0xFFFB923C); // Orange más suave
    }
    if (statusCounts.containsKey('suspended') && statusCounts['suspended']! > 0) {
      return const Color(0xFF94A3B8); // Gray más suave
    }
    return const Color(0xFF10B981); // Green más suave
  }

  /// Obtener color según status individual
  Color _getStatusColor(String status) {
    switch (status) {
      case 'online':
        return const Color(0xFF10B981); // Emerald-500
      case 'offline':
        return const Color(0xFFEF4444); // Red-500
      case 'degraded':
        return const Color(0xFFFB923C); // Orange-400
      case 'suspended':
        return const Color(0xFF94A3B8); // Slate-400
      case 'rebooting':
        return const Color(0xFF06B6D4); // Cyan-500
      default:
        return const Color(0xFF64748B); // Slate-500
    }
  }

  /// Obtener icono según tipo de dispositivo
  IconData _getDeviceIcon(String model) {
    final lowerModel = model.toLowerCase();
    if (lowerModel.contains('modem')) return Icons.router_outlined;
    if (lowerModel.contains('router')) return Icons.wifi_outlined;
    if (lowerModel.contains('gateway')) return Icons.hub_outlined;
    return Icons.device_hub_outlined;
  }
}

/// Clase interna para representar un cluster de dispositivos
class _DeviceCluster {
  final List<Device> devices;
  final LatLng center;

  _DeviceCluster({
    required this.devices,
    required this.center,
  });
}
