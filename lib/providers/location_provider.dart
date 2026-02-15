import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/data/mock_data.dart';
import 'package:uyfi_network_intelligence/models/models.dart';

/// Provider para gestión de ubicaciones
/// Maneja locations y calcula estadísticas por ubicación
class LocationProvider extends ChangeNotifier {
  List<Location> _locations = [];
  List<Device> _devices = [];

  // Getters
  List<Location> get locations => _locations;

  /// Inicializar provider cargando datos desde MockData
  Future<void> initialize() async {
    _locations = List.from(MockData.locations);
    _devices = List.from(MockData.devices);
    notifyListeners();
  }

  /// Actualizar lista de devices (para recalcular estadísticas)
  void updateDevices(List<Device> devices) {
    _devices = devices;
    notifyListeners();
  }

  /// Obtener location por ID
  Location? getLocationById(String id) {
    try {
      return _locations.firstWhere((l) => l.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Obtener devices de una ubicación
  List<Device> getDevicesByLocation(String locationId) {
    return _devices.where((d) => d.locationId == locationId).toList();
  }

  /// Calcular estadísticas en tiempo real para una ubicación
  Map<String, dynamic> getLocationStats(String locationId) {
    final locationDevices = getDevicesByLocation(locationId);
    final total = locationDevices.length;
    final online = locationDevices.where((d) => d.status == 'online').length;
    final offline = locationDevices.where((d) => d.status == 'offline').length;
    final degraded =
        locationDevices.where((d) => d.status == 'degraded').length;
    final suspended =
        locationDevices.where((d) => d.status == 'suspended').length;

    // Calcular salud promedio
    final healthPercentage =
        total > 0 ? (online / total * 100).toDouble() : 0.0;

    // Calcular latencia promedio
    final onlineDevices =
        locationDevices.where((d) => d.status == 'online').toList();
    final avgLatency = onlineDevices.isNotEmpty
        ? onlineDevices.fold(0.0, (sum, d) => sum + d.latency) /
            onlineDevices.length
        : 0.0;

    // Calcular throughput promedio
    final avgThroughput = onlineDevices.isNotEmpty
        ? onlineDevices.fold(0.0, (sum, d) => sum + d.downloadSpeed) /
            onlineDevices.length
        : 0.0;

    return {
      'total': total,
      'online': online,
      'offline': offline,
      'degraded': degraded,
      'suspended': suspended,
      'healthPercentage': healthPercentage,
      'avgLatency': avgLatency,
      'avgThroughput': avgThroughput,
    };
  }

  /// Obtener todas las estadísticas de ubicaciones
  Map<String, Map<String, dynamic>> getAllLocationStats() {
    final stats = <String, Map<String, dynamic>>{};
    for (final location in _locations) {
      stats[location.id] = getLocationStats(location.id);
    }
    return stats;
  }

  /// Obtener ubicación con mejor health
  Location? getBestLocation() {
    if (_locations.isEmpty) return null;

    Location? best;
    double bestHealth = 0.0;

    for (final location in _locations) {
      final stats = getLocationStats(location.id);
      final health = stats['healthPercentage'] as double;
      if (health > bestHealth) {
        bestHealth = health;
        best = location;
      }
    }

    return best;
  }

  /// Obtener ubicación con peor health
  Location? getWorstLocation() {
    if (_locations.isEmpty) return null;

    Location? worst;
    double worstHealth = 100.0;

    for (final location in _locations) {
      final stats = getLocationStats(location.id);
      final health = stats['healthPercentage'] as double;
      if (health < worstHealth) {
        worstHealth = health;
        worst = location;
      }
    }

    return worst;
  }

  /// Obtener total de devices en todas las ubicaciones
  int get totalDevices => _devices.length;

  /// Obtener total de devices online en todas las ubicaciones
  int get totalOnlineDevices =>
      _devices.where((d) => d.status == 'online').length;

  /// Obtener total de devices offline en todas las ubicaciones
  int get totalOfflineDevices =>
      _devices.where((d) => d.status == 'offline').length;

  /// Obtener health promedio de todas las ubicaciones
  double get averageHealth {
    if (_locations.isEmpty) return 0.0;

    final totalHealth = _locations.fold(0.0, (sum, location) {
      final stats = getLocationStats(location.id);
      return sum + (stats['healthPercentage'] as double);
    });

    return totalHealth / _locations.length;
  }
}
