import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:uyfi_network_intelligence/data/mock_data.dart';
import 'package:uyfi_network_intelligence/models/models.dart';

/// Provider para gestión de dispositivos CPE
/// Maneja CRUD, filtros, acciones (suspend/reboot/limit BW) y rows para PlutoGrid
class DeviceProvider extends ChangeNotifier {
  List<Device> _devices = [];
  List<PlutoRow> deviceRows = [];

  // Filtros
  String _statusFilter =
      'all'; // 'all', 'online', 'offline', 'degraded', 'suspended', 'rebooting'
  String _locationFilter = 'all';
  String _typeFilter = 'all'; // 'all', 'residential', 'business'
  String _searchQuery = '';

  // Getters
  List<Device> get devices => _devices;
  String get statusFilter => _statusFilter;
  String get locationFilter => _locationFilter;
  String get typeFilter => _typeFilter;
  String get searchQuery => _searchQuery;

  // Devices filtrados
  List<Device> get filteredDevices {
    return _devices.where((device) {
      // Filtro por status
      if (_statusFilter != 'all' && device.status != _statusFilter) {
        return false;
      }

      // Filtro por ubicación
      if (_locationFilter != 'all' && device.locationId != _locationFilter) {
        return false;
      }

      // Filtro por tipo
      if (_typeFilter != 'all' && device.type != _typeFilter) {
        return false;
      }

      // Búsqueda por serial, MAC o modelo
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        return device.serial.toLowerCase().contains(query) ||
            device.mac.toLowerCase().contains(query) ||
            device.model.toLowerCase().contains(query);
      }

      return true;
    }).toList();
  }

  // Estadísticas rápidas
  int get totalDevices => _devices.length;
  int get onlineDevices => _devices.where((d) => d.status == 'online').length;
  int get offlineDevices => _devices.where((d) => d.status == 'offline').length;
  int get degradedDevices =>
      _devices.where((d) => d.status == 'degraded').length;
  int get suspendedDevices =>
      _devices.where((d) => d.status == 'suspended').length;
  int get rebootingDevices =>
      _devices.where((d) => d.status == 'rebooting').length;

  /// Inicializar provider cargando datos desde MockData
  Future<void> initialize() async {
    _devices = List.from(MockData.devices);
    _buildDeviceRows();
    notifyListeners();
  }

  /// Construir rows para PlutoGrid
  /// Se llama después de cada cambio en la lista de devices
  void _buildDeviceRows() {
    deviceRows.clear();

    for (Device device in filteredDevices) {
      deviceRows.add(PlutoRow(cells: {
        'id': PlutoCell(value: device.id),
        'serial': PlutoCell(value: device.serial),
        'mac': PlutoCell(value: device.mac),
        'model': PlutoCell(value: device.model),
        'type': PlutoCell(value: device.type),
        'firmware': PlutoCell(value: device.firmware),
        'location': PlutoCell(value: device.locationId),
        'subscriber': PlutoCell(value: device.subscriberId), // Puede ser null
        'status': PlutoCell(value: device.status),
        'ipAddress': PlutoCell(value: device.ipAddress ?? 'N/A'),
        'latency': PlutoCell(value: device.latency),
        'signal': PlutoCell(value: device.signalStrength),
        'uptime': PlutoCell(
            value: device.uptimeSeconds), // Guardar segundos no porcentaje
        'downloadSpeed': PlutoCell(value: device.downloadSpeed),
        'uploadSpeed': PlutoCell(value: device.uploadSpeed),
        'packetLoss': PlutoCell(value: device.packetLoss),
        'bandwidthLimit': PlutoCell(value: device.bandwidthLimit),
        'lastHeartbeat': PlutoCell(value: device.lastHeartbeat),
        'acciones': PlutoCell(
            value: ''), // Columna de acciones (sin valor, solo renderers)
        '_objeto': PlutoCell(
            value: device), // Objeto completo oculto (mismo nombre que en grid)
      }));
    }
  }

  /// Agregar nuevo device
  Future<void> addDevice(Device device) async {
    _devices.add(device);
    _buildDeviceRows();
    notifyListeners();
  }

  /// Actualizar device existente
  Future<void> updateDevice(String id, Device updatedDevice) async {
    final index = _devices.indexWhere((d) => d.id == id);
    if (index != -1) {
      _devices[index] = updatedDevice;
      _buildDeviceRows();
      notifyListeners();
    }
  }

  /// Eliminar device
  Future<void> deleteDevice(String id) async {
    _devices.removeWhere((d) => d.id == id);
    _buildDeviceRows();
    notifyListeners();
  }

  /// Suspender device (cambiar status a 'suspended')
  Future<void> suspendDevice(String id, {String? notes}) async {
    final index = _devices.indexWhere((d) => d.id == id);
    if (index != -1) {
      _devices[index] = _devices[index].copyWith(
        status: 'suspended',
        notes: notes ?? 'Dispositivo suspendido manualmente',
      );
      _buildDeviceRows();
      notifyListeners();
    }
  }

  /// Reactivar device suspendido
  Future<void> reactivateDevice(String id) async {
    final index = _devices.indexWhere((d) => d.id == id);
    if (index != -1) {
      _devices[index] = _devices[index].copyWith(
        status: 'online',
        notes: 'Dispositivo reactivado',
      );
      _buildDeviceRows();
      notifyListeners();
    }
  }

  /// Reiniciar device (cambiar status a 'rebooting' por 30 segundos, luego 'online')
  Future<void> rebootDevice(String id) async {
    final index = _devices.indexWhere((d) => d.id == id);
    if (index != -1) {
      // Cambiar a 'rebooting'
      _devices[index] = _devices[index].copyWith(
        status: 'rebooting',
        lastReboot: DateTime.now(),
      );
      _buildDeviceRows();
      notifyListeners();

      // Simular reinicio (10 segundos para demo)
      await Future.delayed(const Duration(seconds: 10));

      // Volver a online
      final currentIndex = _devices.indexWhere((d) => d.id == id);
      if (currentIndex != -1) {
        _devices[currentIndex] = _devices[currentIndex].copyWith(
          status: 'online',
          lastHeartbeat: DateTime.now(),
          uptimeSeconds: 0, // Reset uptime
        );
        _buildDeviceRows();
        notifyListeners();
      }
    }
  }

  /// Limitar ancho de banda temporalmente
  Future<void> limitBandwidth(String id, int newLimit) async {
    final index = _devices.indexWhere((d) => d.id == id);
    if (index != -1) {
      _devices[index] = _devices[index].copyWith(
        bandwidthLimit: newLimit,
        notes: 'Ancho de banda limitado a $newLimit Mbps',
      );
      _buildDeviceRows();
      notifyListeners();
    }
  }

  /// Asignar perfil QoS a device
  Future<void> assignQoSProfile(String deviceId, String qosProfileId) async {
    final index = _devices.indexWhere((d) => d.id == deviceId);
    if (index != -1) {
      _devices[index] = _devices[index].copyWith(
        qosProfileId: qosProfileId,
      );
      _buildDeviceRows();
      notifyListeners();
    }
  }

  /// Establecer filtro de status
  void setStatusFilter(String status) {
    _statusFilter = status;
    _buildDeviceRows();
    notifyListeners();
  }

  /// Establecer filtro de ubicación
  void setLocationFilter(String locationId) {
    _locationFilter = locationId;
    _buildDeviceRows();
    notifyListeners();
  }

  /// Establecer filtro de tipo
  void setTypeFilter(String type) {
    _typeFilter = type;
    _buildDeviceRows();
    notifyListeners();
  }

  /// Establecer búsqueda
  void setSearchQuery(String query) {
    _searchQuery = query;
    _buildDeviceRows();
    notifyListeners();
  }

  /// Limpiar todos los filtros
  void clearFilters() {
    _statusFilter = 'all';
    _locationFilter = 'all';
    _typeFilter = 'all';
    _searchQuery = '';
    _buildDeviceRows();
    notifyListeners();
  }

  /// Obtener device por ID
  Device? getDeviceById(String id) {
    try {
      return _devices.firstWhere((d) => d.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Obtener devices por ubicación
  List<Device> getDevicesByLocation(String locationId) {
    return _devices.where((d) => d.locationId == locationId).toList();
  }

  /// Obtener devices por subscriber
  List<Device> getDevicesBySubscriber(String subscriberId) {
    return _devices.where((d) => d.subscriberId == subscriberId).toList();
  }
}
