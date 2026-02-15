import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:uyfi_network_intelligence/data/mock_data.dart';
import 'package:uyfi_network_intelligence/models/models.dart';

/// Provider para gestión de subscribers (clientes)
/// Maneja CRUD, asignación de devices, cambios de plan
class SubscriberProvider extends ChangeNotifier {
  List<Subscriber> _subscribers = [];
  List<PlutoRow> subscriberRows = []; // Rows para PlutoGrid

  // Filtros
  String _statusFilter = 'all'; // 'all', 'active', 'suspended', 'limited'
  String _tierFilter = 'all'; // 'all', 'residential', 'business'
  String _searchQuery = '';

  // Getters
  List<Subscriber> get subscribers => _subscribers;
  String get statusFilter => _statusFilter;
  String get tierFilter => _tierFilter;
  String get searchQuery => _searchQuery;

  // Subscribers filtrados
  List<Subscriber> get filteredSubscribers {
    return _subscribers.where((subscriber) {
      // Filtro por status
      if (_statusFilter != 'all' && subscriber.accountStatus != _statusFilter) {
        return false;
      }

      // Filtro por tier
      if (_tierFilter != 'all' && subscriber.serviceTier != _tierFilter) {
        return false;
      }

      // Búsqueda por nombre o email
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        return subscriber.name.toLowerCase().contains(query) ||
            subscriber.email.toLowerCase().contains(query);
      }

      return true;
    }).toList();
  }

  // Estadísticas rápidas
  int get totalSubscribers => _subscribers.length;
  int get activeSubscribers =>
      _subscribers.where((s) => s.accountStatus == 'active').length;
  int get suspendedSubscribers =>
      _subscribers.where((s) => s.accountStatus == 'suspended').length;
  int get limitedSubscribers =>
      _subscribers.where((s) => s.accountStatus == 'limited').length;
  int get totalBandwidthAllocated =>
      _subscribers.fold(0, (sum, s) => sum + s.bandwidthLimit);

  /// Construir rows para PlutoGrid
  /// Se llama después de cada cambio en _subscribers
  void _buildSubscriberRows() {
    subscriberRows.clear();

    for (Subscriber subscriber in _subscribers) {
      subscriberRows.add(PlutoRow(cells: {
        'name': PlutoCell(value: subscriber.name),
        'email': PlutoCell(value: subscriber.email),
        'phone': PlutoCell(value: subscriber.phone ?? ''),
        'servicePlan': PlutoCell(value: subscriber.servicePlan),
        'deviceCount': PlutoCell(value: subscriber.deviceCount),
        'bandwidthLimit': PlutoCell(value: subscriber.bandwidthLimit),
        'accountStatus': PlutoCell(value: subscriber.accountStatus),
        'actions': PlutoCell(value: 'actions'),
        '_objeto': PlutoCell(value: subscriber), // Objeto completo oculto
      }));
    }
  }

  /// Inicializar provider cargando datos desde MockData
  Future<void> initialize() async {
    _subscribers = List.from(MockData.subscribers);
    _buildSubscriberRows(); // Construir rows para PlutoGrid
    notifyListeners();
  }

  /// Agregar nuevo subscriber
  Future<void> addSubscriber(Subscriber subscriber) async {
    _subscribers.add(subscriber);
    _buildSubscriberRows(); // Reconstruir rows
    notifyListeners();
  }

  /// Actualizar subscriber existente
  Future<void> updateSubscriber(String id, Subscriber updatedSubscriber) async {
    final index = _subscribers.indexWhere((s) => s.id == id);
    if (index != -1) {
      _subscribers[index] = updatedSubscriber;
      _buildSubscriberRows(); // Reconstruir rows
      notifyListeners();
    }
  }

  /// Eliminar subscriber
  Future<void> deleteSubscriber(String id) async {
    _subscribers.removeWhere((s) => s.id == id);
    _buildSubscriberRows(); // Reconstruir rows
    notifyListeners();
  }

  /// Suspender subscriber
  Future<void> suspendSubscriber(String id, {String? notes}) async {
    final index = _subscribers.indexWhere((s) => s.id == id);
    if (index != -1) {
      _subscribers[index] = _subscribers[index].copyWith(
        accountStatus: 'suspended',
        notes: notes ?? 'Cuenta suspendida',
      );
      _buildSubscriberRows(); // Reconstruir rows
      notifyListeners();
    }
  }

  /// Reactivar subscriber
  Future<void> reactivateSubscriber(String id) async {
    final index = _subscribers.indexWhere((s) => s.id == id);
    if (index != -1) {
      _subscribers[index] = _subscribers[index].copyWith(
        accountStatus: 'active',
        notes: 'Cuenta reactivada',
      );
      _buildSubscriberRows(); // Reconstruir rows
      notifyListeners();
    }
  }

  /// Limitar ancho de banda de subscriber
  Future<void> limitSubscriber(String id, int bandwidthLimit) async {
    final index = _subscribers.indexWhere((s) => s.id == id);
    if (index != -1) {
      _subscribers[index] = _subscribers[index].copyWith(
        accountStatus: 'limited',
        bandwidthLimit: bandwidthLimit,
        notes: 'Ancho de banda limitado a $bandwidthLimit Mbps',
      );
      _buildSubscriberRows(); // Reconstruir rows
      notifyListeners();
    }
  }

  /// Cambiar plan de servicio de subscriber
  Future<void> changeServicePlan(
      String id, String newPlan, int newBandwidthLimit) async {
    final index = _subscribers.indexWhere((s) => s.id == id);
    if (index != -1) {
      _subscribers[index] = _subscribers[index].copyWith(
        servicePlan: newPlan,
        bandwidthLimit: newBandwidthLimit,
        notes: 'Plan actualizado a $newPlan',
      );
      _buildSubscriberRows(); // Reconstruir rows
      notifyListeners();
    }
  }

  /// Asignar device a subscriber
  Future<void> assignDevice(String subscriberId, String deviceId) async {
    final index = _subscribers.indexWhere((s) => s.id == subscriberId);
    if (index != -1) {
      final currentDevices = List<String>.from(_subscribers[index].deviceIds);
      if (!currentDevices.contains(deviceId)) {
        currentDevices.add(deviceId);
        _subscribers[index] = _subscribers[index].copyWith(
          deviceIds: currentDevices,
        );
        _buildSubscriberRows(); // Reconstruir rows
        notifyListeners();
      }
    }
  }

  /// Desasignar device de subscriber
  Future<void> unassignDevice(String subscriberId, String deviceId) async {
    final index = _subscribers.indexWhere((s) => s.id == subscriberId);
    if (index != -1) {
      final currentDevices = List<String>.from(_subscribers[index].deviceIds);
      currentDevices.remove(deviceId);
      _subscribers[index] = _subscribers[index].copyWith(
        deviceIds: currentDevices,
      );
      _buildSubscriberRows(); // Reconstruir rows
      notifyListeners();
    }
  }

  /// Establecer filtro de status
  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  /// Establecer filtro de tier
  void setTierFilter(String tier) {
    _tierFilter = tier;
    notifyListeners();
  }

  /// Establecer búsqueda
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Limpiar filtros
  void clearFilters() {
    _statusFilter = 'all';
    _tierFilter = 'all';
    _searchQuery = '';
    notifyListeners();
  }

  /// Obtener subscriber por ID
  Subscriber? getSubscriberById(String id) {
    try {
      return _subscribers.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Obtener subscriber por deviceId
  Subscriber? getSubscriberByDevice(String deviceId) {
    try {
      return _subscribers.firstWhere((s) => s.deviceIds.contains(deviceId));
    } catch (e) {
      return null;
    }
  }
}
