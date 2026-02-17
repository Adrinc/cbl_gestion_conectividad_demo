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
            child: _IndividualDeviceMarker(
              device: device,
              onTap: () => onDeviceTap(device),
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
            child: _IndividualDeviceMarker(
              device: device,
              onTap: () => onDeviceTap(device),
            ),
          );
        } else {
          // Mostrar cluster
          return Marker(
            point: cluster.center,
            width: 70,
            height: 70,
            child: _ClusterMarker(
              cluster: cluster,
              onTap: () => onClusterTap(cluster.devices, cluster.center),
            ),
          );
        }
      }).toList(),
    );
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
      final centerLat =
          nearbyDevices.map((d) => d.latitude).reduce((a, b) => a + b) /
              nearbyDevices.length;
      final centerLng =
          nearbyDevices.map((d) => d.longitude).reduce((a, b) => a + b) /
              nearbyDevices.length;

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

/// Widget con hover para marcador individual de dispositivo
class _IndividualDeviceMarker extends StatefulWidget {
  final Device device;
  final VoidCallback onTap;

  const _IndividualDeviceMarker({
    required this.device,
    required this.onTap,
  });

  @override
  State<_IndividualDeviceMarker> createState() =>
      _IndividualDeviceMarkerState();
}

class _IndividualDeviceMarkerState extends State<_IndividualDeviceMarker>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // Iniciar animación si está rebooting
    if (widget.device.status.toLowerCase() == 'rebooting') {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(_IndividualDeviceMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Controlar animación según el estado
    if (widget.device.status.toLowerCase() == 'rebooting') {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      if (_pulseController.isAnimating) {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'online':
        return const Color(0xFF10B981);
      case 'offline':
        return const Color(0xFFEF4444);
      case 'degraded':
        return const Color(0xFFFB923C);
      case 'suspended':
        return const Color(0xFF94A3B8);
      case 'rebooting':
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData _getDeviceIcon(String model) {
    final lowerModel = model.toLowerCase();
    if (lowerModel.contains('modem')) return Icons.router_outlined;
    if (lowerModel.contains('router')) return Icons.wifi_outlined;
    if (lowerModel.contains('gateway')) return Icons.hub_outlined;
    return Icons.device_hub_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.device.status.toLowerCase();
    final markerColor = _getStatusColor(status);
    final icon = _getDeviceIcon(widget.device.model);
    final isRebooting = status == 'rebooting';

    Widget markerContent = Stack(
      alignment: Alignment.center,
      children: [
        // Halo exterior (glow effect) - con pulso si está rebooting
        if (isRebooting)
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Container(
                width: 48 * _pulseAnimation.value,
                height: 48 * _pulseAnimation.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: markerColor.withOpacity(0.3 / _pulseAnimation.value),
                  boxShadow: [
                    BoxShadow(
                      color: markerColor.withOpacity(0.5),
                      blurRadius: 20 * _pulseAnimation.value,
                      spreadRadius: 4 * _pulseAnimation.value,
                    ),
                  ],
                ),
              );
            },
          )
        else
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: markerColor.withOpacity(_isHovered ? 0.3 : 0.2),
              boxShadow: [
                BoxShadow(
                  color: markerColor.withOpacity(_isHovered ? 0.6 : 0.4),
                  blurRadius: _isHovered ? 16 : 12,
                  spreadRadius: _isHovered ? 3 : 2,
                ),
              ],
            ),
          ),
        // Círculo principal con rotación si está rebooting
        if (isRebooting)
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _pulseController.value * 2 * 3.14159,
                child: child,
              );
            },
            child: Container(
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
                Icons.refresh,
                color: markerColor,
                size: 20,
              ),
            ),
          )
        else
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: markerColor,
                width: _isHovered ? 4 : 3,
              ),
            ),
            child: Icon(
              icon,
              color: markerColor,
              size: _isHovered ? 20 : 18,
            ),
          ),
        // Indicador de status (punto pequeño)
        if (status == 'online' && !isRebooting)
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              width: _isHovered ? 12 : 10,
              height: _isHovered ? 12 : 10,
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

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.15 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: markerContent,
        ),
      ),
    );
  }
}

/// Widget con hover para marcador de cluster
class _ClusterMarker extends StatefulWidget {
  final _DeviceCluster cluster;
  final VoidCallback onTap;

  const _ClusterMarker({
    required this.cluster,
    required this.onTap,
  });

  @override
  State<_ClusterMarker> createState() => _ClusterMarkerState();
}

class _ClusterMarkerState extends State<_ClusterMarker> {
  bool _isHovered = false;

  Map<String, int> _getStatusCounts(List<Device> devices) {
    final counts = <String, int>{};
    for (final device in devices) {
      final status = device.status.toLowerCase();
      counts[status] = (counts[status] ?? 0) + 1;
    }
    return counts;
  }

  Color _getDominantStatusColor(Map<String, int> statusCounts) {
    if (statusCounts.isEmpty) return const Color(0xFF64748B);

    if (statusCounts.containsKey('offline') && statusCounts['offline']! > 0) {
      return const Color(0xFFEF4444);
    }
    if (statusCounts.containsKey('degraded') && statusCounts['degraded']! > 0) {
      return const Color(0xFFFB923C);
    }
    if (statusCounts.containsKey('suspended') &&
        statusCounts['suspended']! > 0) {
      return const Color(0xFF94A3B8);
    }
    return const Color(0xFF10B981);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'online':
        return const Color(0xFF10B981);
      case 'offline':
        return const Color(0xFFEF4444);
      case 'degraded':
        return const Color(0xFFFB923C);
      case 'suspended':
        return const Color(0xFF94A3B8);
      case 'rebooting':
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFF64748B);
    }
  }

  List<Widget> _buildStatusIndicators(Map<String, int> statusCounts) {
    final indicators = <Widget>[];

    final sortedStatuses = statusCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (var i = 0; i < math.min(3, sortedStatuses.length); i++) {
      final status = sortedStatuses[i].key;
      final color = _getStatusColor(status);

      indicators.add(
        Container(
          width: _isHovered ? 7 : 6,
          height: _isHovered ? 7 : 6,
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

  @override
  Widget build(BuildContext context) {
    final statusCounts = _getStatusCounts(widget.cluster.devices);
    final dominantColor = _getDominantStatusColor(statusCounts);
    final totalDevices = widget.cluster.devices.length;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Anillo exterior animado
              Container(
                width: _isHovered ? 74 : 70,
                height: _isHovered ? 74 : 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: dominantColor.withOpacity(_isHovered ? 0.4 : 0.3),
                    width: _isHovered ? 3 : 2,
                  ),
                ),
              ),
              // Círculo principal del cluster
              Container(
                width: _isHovered ? 60 : 56,
                height: _isHovered ? 60 : 56,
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
                      color: dominantColor.withOpacity(_isHovered ? 0.7 : 0.5),
                      blurRadius: _isHovered ? 18 : 15,
                      spreadRadius: _isHovered ? 4 : 3,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Número de dispositivos
                    Text(
                      totalDevices.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _isHovered ? 22 : 20,
                        fontWeight: FontWeight.bold,
                        shadows: const [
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
          ),
        ),
      ),
    );
  }
}
