import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:uyfi_network_intelligence/models/models.dart';
import 'package:uyfi_network_intelligence/providers/providers.dart';
import 'package:uyfi_network_intelligence/pages/network_map/widgets/device_detail_panel.dart';
import 'package:uyfi_network_intelligence/pages/network_map/widgets/heatmap_layer.dart';
import 'package:uyfi_network_intelligence/pages/network_map/widgets/device_cluster_layer.dart';
import 'package:uyfi_network_intelligence/pages/network_map/widgets/unified_control_panel.dart';
import 'package:uyfi_network_intelligence/pages/network_map/widgets/zoom_controls.dart';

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
  Set<String> _statusFilters = {
    'online',
    'offline',
    'degraded',
    'suspended',
    'rebooting'
  };
  bool _showHeatmap = false;
  double _currentZoom = 6.0;

  // Centro inicial: Ciudad de México
  static const LatLng _initialCenter = LatLng(19.4326, -99.1332);
  static const double _initialZoom = 6.0;

  @override
  void initState() {
    super.initState();
    // Listener para tracking de zoom
    _mapController.mapEventStream.listen((event) {
      if (event is MapEventMove || event is MapEventRotate) {
        setState(() {
          _currentZoom = _mapController.camera.zoom;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final deviceProvider = context.watch<DeviceProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final analyticsProvider = context.watch<AnalyticsProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final alertProvider = context.watch<AlertProvider>();

    // Mostrar indicador de carga mientras se inicializan los datos
    if (deviceProvider.devices.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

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
              // Map tiles (configurable from Settings)
              TileLayer(
                urlTemplate: settingsProvider.tileUrlTemplate,
                userAgentPackageName: 'com.cbluna.uyfi',
                maxZoom: 19,
                tileProvider: CancellableNetworkTileProvider(),
              ),

              // Heatmap layer (si está activado)
              if (_showHeatmap)
                HeatmapLayer(
                  devices: filteredDevices,
                  maxBandwidth: 1000.0,
                ),

              // Device markers con clustering
              DeviceClusterLayer(
                devices: filteredDevices,
                currentZoom: _currentZoom,
                onDeviceTap: (device) {
                  setState(() {
                    _selectedDevice = device;
                  });
                },
                onClusterTap: (devices, center) {
                  // Hacer zoom al cluster
                  _mapController.move(center, _currentZoom + 2);
                },
              ),
            ],
          ),

          // Unified Control Panel (top-right) - combina KPIs y controles
          Positioned(
            top: 20,
            right: 20,
            child: UnifiedControlPanel(
              totalDevices: deviceProvider.totalDevices,
              onlineDevices: deviceProvider.onlineDevices,
              offlineDevices: deviceProvider.offlineDevices,
              degradedDevices: deviceProvider.degradedDevices,
              activeAlerts: alertProvider.activeAlerts,
              networkHealth:
                  analyticsProvider.currentMetrics?.networkHealthScore ?? 0,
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

          // Zoom Controls (bottom-right)
          Positioned(
            bottom: 20,
            right: 20,
            child: ZoomControls(
              onZoomIn: () {
                final currentZoom = _mapController.camera.zoom;
                _mapController.move(
                  _mapController.camera.center,
                  currentZoom + 1,
                );
              },
              onZoomOut: () {
                final currentZoom = _mapController.camera.zoom;
                _mapController.move(
                  _mapController.camera.center,
                  currentZoom - 1,
                );
              },
              onCenter: () {
                _mapController.move(_initialCenter, _initialZoom);
                setState(() {
                  _selectedLocationId = null;
                });
              },
            ),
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
