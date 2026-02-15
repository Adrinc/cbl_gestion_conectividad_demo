import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:uyfi_network_intelligence/models/models.dart';
import 'package:uyfi_network_intelligence/providers/providers.dart';
import 'package:uyfi_network_intelligence/pages/network_map/widgets/kpi_panel.dart';
import 'package:uyfi_network_intelligence/pages/network_map/widgets/device_detail_panel.dart';
import 'package:uyfi_network_intelligence/pages/network_map/widgets/map_controls.dart';
import 'package:uyfi_network_intelligence/pages/network_map/widgets/heatmap_layer.dart';
import 'package:uyfi_network_intelligence/widgets/widgets.dart';

class NetworkMapPage extends StatefulWidget {
  const NetworkMapPage({super.key});

  @override
  State<NetworkMapPage> createState() => _NetworkMapPageState();
}

class _NetworkMapPageState extends State<NetworkMapPage>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  Device? _selectedDevice;
  String? _selectedLocationId;
  Set<String> _statusFilters = {'online', 'offline', 'degraded', 'suspended'};
  bool _showHeatmap = false;

  // Centro inicial: Ciudad de México
  static const LatLng _initialCenter = LatLng(19.4326, -99.1332);
  static const double _initialZoom = 6.0;

  @override
  Widget build(BuildContext context) {
    final deviceProvider = context.watch<DeviceProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final analyticsProvider = context.watch<AnalyticsProvider>();
    final alertProvider = context.watch<AlertProvider>();

    // Filtrar dispositivos según filtros activos
    final filteredDevices = deviceProvider.devices
        .where((device) => _statusFilters.contains(device.status.toLowerCase()))
        .toList();

    return Scaffold(
      body: Stack(
        children: [
          // Mapa principal
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: _initialZoom,
              minZoom: 5.0,
              maxZoom: 18.0,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              // OpenStreetMap tiles
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.cbluna.uyfi',
                maxZoom: 19,
              ),

              // Heatmap layer (si está activado)
              if (_showHeatmap)
                HeatmapLayer(
                  devices: filteredDevices,
                  maxBandwidth: 1000.0,
                ),

              // Device markers
              MarkerLayer(
                markers: filteredDevices.map((device) {
                  return Marker(
                    point: LatLng(device.latitude, device.longitude),
                    width: 50,
                    height: 50,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDevice = device;
                        });
                      },
                      child: _buildDeviceMarker(device),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // KPI Panel (top-right)
          Positioned(
            top: 20,
            right: 20,
            child: KPIPanel(
              totalDevices: deviceProvider.totalDevices,
              onlineDevices: deviceProvider.onlineDevices,
              offlineDevices: deviceProvider.offlineDevices,
              degradedDevices: deviceProvider.degradedDevices,
              activeAlerts: alertProvider.activeAlerts,
              networkHealth:
                  analyticsProvider.currentMetrics?.networkHealthScore ?? 0,
            ),
          ),

          // Map Controls (top-left)
          Positioned(
            top: 20,
            left: 20,
            child: MapControls(
              locations: locationProvider.locations,
              selectedLocationId: _selectedLocationId,
              onLocationChanged: _handleLocationChange,
              statusFilters: _statusFilters,
              onStatusToggle: _handleStatusToggle,
              showHeatmap: _showHeatmap,
              onHeatmapToggle: (value) {
                setState(() {
                  _showHeatmap = value;
                });
              },
            ),
          ),

          // Heatmap Legend (bottom-left, solo si heatmap está activo)
          if (_showHeatmap)
            const Positioned(
              bottom: 20,
              left: 20,
              child: HeatmapLegend(),
            ),

          // Device Detail Panel (sliding from right)
          if (_selectedDevice != null)
            Positioned(
              top: 0,
              right: 0,
              bottom: 0,
              child: DeviceDetailPanel(
                device: _selectedDevice!,
                onClose: () {
                  setState(() {
                    _selectedDevice = null;
                  });
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDeviceMarker(Device device) {
    final status = device.status.toLowerCase();
    Color markerColor;
    IconData markerIcon;

    // Color según status
    switch (status) {
      case 'online':
        markerColor = const Color(0xFF059669); // Green
        break;
      case 'offline':
        markerColor = const Color(0xFFDC2626); // Red
        break;
      case 'degraded':
        markerColor = const Color(0xFFF59E0B); // Amber
        break;
      case 'suspended':
        markerColor = const Color(0xFF64748B); // Gray
        break;
      case 'rebooting':
        markerColor = const Color(0xFF0EA5E9); // Blue
        break;
      default:
        markerColor = const Color(0xFF64748B); // Gray
    }

    // Icono según tipo
    final model = device.model.toLowerCase();
    if (model.contains('modem')) {
      markerIcon = Icons.router;
    } else if (model.contains('router')) {
      markerIcon = Icons.settings_input_antenna;
    } else if (model.contains('gateway')) {
      markerIcon = Icons.hub;
    } else {
      markerIcon = Icons.devices;
    }

    // Animación de pulso para dispositivos online
    final shouldPulse = status == 'online';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.0, end: shouldPulse ? 1.2 : 1.0),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeInOut,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      onEnd: () {
        if (shouldPulse && mounted) {
          setState(() {}); // Trigger rebuild para continuar animación
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Círculo de fondo con sombra
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: markerColor.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: markerColor,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: markerColor.withOpacity(0.4),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          // Icono
          Icon(
            markerIcon,
            color: markerColor,
            size: 24,
          ),
        ],
      ),
    );
  }

  void _handleLocationChange(String? locationId) {
    setState(() {
      _selectedLocationId = locationId;
    });

    if (locationId == null) {
      // Vista general de México
      _mapController.move(_initialCenter, 6.0);
    } else {
      // Centrar en ubicación específica
      final locationProvider = context.read<LocationProvider>();
      final location = locationProvider.getLocationById(locationId);
      if (location != null) {
        _mapController.move(
          LatLng(location.latitude, location.longitude),
          11.0, // Zoom más cercano para ciudad específica
        );
      }
    }
  }

  void _handleStatusToggle(String status) {
    setState(() {
      if (_statusFilters.contains(status)) {
        _statusFilters.remove(status);
      } else {
        _statusFilters.add(status);
      }
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
