import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/data/mock_data.dart';
import 'package:uyfi_network_intelligence/models/models.dart';

/// Provider para gestión de perfiles QoS
/// Maneja profiles, asignación a devices, CRUD
class QoSProfileProvider extends ChangeNotifier {
  List<QoSProfile> _profiles = [];
  List<Device> _devices = [];

  // Filtros
  String _tierFilter = 'all'; // 'all', 'residential', 'business'
  String _priorityFilter = 'all'; // 'all', 'low', 'medium', 'high', 'critical'

  // Getters
  List<QoSProfile> get profiles => _profiles;
  String get tierFilter => _tierFilter;
  String get priorityFilter => _priorityFilter;

  // Profiles filtrados
  List<QoSProfile> get filteredProfiles {
    return _profiles.where((profile) {
      // Filtro por tier
      if (_tierFilter != 'all' && profile.tier != _tierFilter) {
        return false;
      }

      // Filtro por priority
      if (_priorityFilter != 'all' && profile.priority != _priorityFilter) {
        return false;
      }

      return true;
    }).toList();
  }

  // Estadísticas rápidas
  int get totalProfiles => _profiles.length;
  int get residentialProfiles =>
      _profiles.where((p) => p.tier == 'residential').length;
  int get businessProfiles =>
      _profiles.where((p) => p.tier == 'business').length;
  int get devicesWithQoS =>
      _devices.where((d) => d.qosProfileId != null).length;

  /// Ancho de banda total asignado (suma de downloadLimits de devices con QoS)
  int get totalBandwidthAssigned {
    return _devices.fold(0, (sum, device) {
      if (device.qosProfileId != null) {
        final profile = getProfileById(device.qosProfileId!);
        return sum + (profile?.downloadLimit ?? 0);
      }
      return sum;
    });
  }

  /// Inicializar provider cargando datos desde MockData
  Future<void> initialize() async {
    _profiles = List.from(MockData.qosProfiles);
    _devices = List.from(MockData.devices);
    notifyListeners();
  }

  /// Actualizar lista de devices (para recalcular estadísticas)
  void updateDevices(List<Device> devices) {
    _devices = devices;
    notifyListeners();
  }

  /// Agregar nuevo profile
  Future<void> addProfile(QoSProfile profile) async {
    _profiles.add(profile);
    notifyListeners();
  }

  /// Actualizar profile existente
  Future<void> updateProfile(String id, QoSProfile updatedProfile) async {
    final index = _profiles.indexWhere((p) => p.id == id);
    if (index != -1) {
      _profiles[index] = updatedProfile;
      notifyListeners();
    }
  }

  /// Eliminar profile
  Future<void> deleteProfile(String id) async {
    // Verificar que no haya devices usando este profile
    final devicesUsingProfile =
        _devices.where((d) => d.qosProfileId == id).length;
    if (devicesUsingProfile > 0) {
      throw Exception(
          'No se puede eliminar el perfil. $devicesUsingProfile dispositivos lo están usando.');
    }

    _profiles.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  /// Establecer filtro de tier
  void setTierFilter(String tier) {
    _tierFilter = tier;
    notifyListeners();
  }

  /// Establecer filtro de priority
  void setPriorityFilter(String priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  /// Limpiar filtros
  void clearFilters() {
    _tierFilter = 'all';
    _priorityFilter = 'all';
    notifyListeners();
  }

  /// Obtener profile por ID
  QoSProfile? getProfileById(String id) {
    try {
      return _profiles.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Obtener devices usando un profile
  List<Device> getDevicesByProfile(String profileId) {
    return _devices.where((d) => d.qosProfileId == profileId).toList();
  }

  /// Contar devices por profile
  int getDeviceCountByProfile(String profileId) {
    return _devices.where((d) => d.qosProfileId == profileId).length;
  }

  /// Obtener perfiles residenciales ordenados por bandwidth
  List<QoSProfile> get residentialProfilesSorted {
    return _profiles.where((p) => p.tier == 'residential').toList()
      ..sort((a, b) => a.downloadLimit.compareTo(b.downloadLimit));
  }

  /// Obtener perfiles business ordenados por bandwidth
  List<QoSProfile> get businessProfilesSorted {
    return _profiles.where((p) => p.tier == 'business').toList()
      ..sort((a, b) => a.downloadLimit.compareTo(b.downloadLimit));
  }

  /// Obtener profile recomendado según uso del device
  QoSProfile? getRecommendedProfile(Device device) {
    // Lógica simple: recomendar según velocidad de descarga actual
    final currentSpeed = device.downloadSpeed;

    final suitableProfiles = _profiles.where((p) {
      // Filtrar por tipo de device
      if (device.type == 'residential' && p.tier != 'residential') {
        return false;
      }
      if (device.type == 'business' && p.tier != 'business') {
        return false;
      }

      // Buscar profile con límite mayor al uso actual pero no excesivo
      return p.downloadLimit >= currentSpeed &&
          p.downloadLimit <= currentSpeed * 1.5;
    }).toList();

    if (suitableProfiles.isEmpty) {
      // Si no hay adecuado, devolver el de mayor capacidad del tier
      final tierProfiles = _profiles
          .where((p) => p.tier == device.type)
          .toList()
        ..sort((a, b) => b.downloadLimit.compareTo(a.downloadLimit));
      return tierProfiles.isNotEmpty ? tierProfiles.first : null;
    }

    // Devolver el más económico (menor límite) de los adecuados
    suitableProfiles.sort((a, b) => a.downloadLimit.compareTo(b.downloadLimit));
    return suitableProfiles.first;
  }
}
