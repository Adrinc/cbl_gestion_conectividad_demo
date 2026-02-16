import 'package:flutter/material.dart';
import 'package:pluto_grid/pluto_grid.dart';
import 'package:uyfi_network_intelligence/data/mock_data.dart';
import 'package:uyfi_network_intelligence/models/models.dart';

/// Provider para gestión de alertas
/// Maneja alerts, resolución, filtros y creación de nuevas alertas
class AlertProvider extends ChangeNotifier {
  List<Alert> _alerts = [];
  List<PlutoRow> alertRows = []; // Rows para PlutoGrid

  // Filtros
  String _severityFilter = 'all'; // 'all', 'info', 'warning', 'critical'
  String _typeFilter =
      'all'; // 'all', 'offline', 'high_latency', 'bandwidth_exceeded', 'firmware_update', 'security'
  String _statusFilter = 'all'; // 'all', 'active', 'resolved'

  // Getters
  List<Alert> get alerts => _alerts;
  String get severityFilter => _severityFilter;
  String get typeFilter => _typeFilter;
  String get statusFilter => _statusFilter;

  // Alerts filtradas
  List<Alert> get filteredAlerts {
    return _alerts.where((alert) {
      // Filtro por severity
      if (_severityFilter != 'all' && alert.severity != _severityFilter) {
        return false;
      }

      // Filtro por type
      if (_typeFilter != 'all' && alert.type != _typeFilter) {
        return false;
      }

      // Filtro por status (resolved/active)
      if (_statusFilter == 'active' && alert.resolved) {
        return false;
      }
      if (_statusFilter == 'resolved' && !alert.resolved) {
        return false;
      }

      return true;
    }).toList()
      ..sort(
          (a, b) => b.timestamp.compareTo(a.timestamp)); // Más reciente primero
  }

  // Estadísticas rápidas
  int get totalAlerts => _alerts.length;
  int get activeAlerts => _alerts.where((a) => !a.resolved).length;
  int get resolvedAlerts => _alerts.where((a) => a.resolved).length;
  int get criticalAlerts =>
      _alerts.where((a) => a.severity == 'critical' && !a.resolved).length;
  int get warningAlerts =>
      _alerts.where((a) => a.severity == 'warning' && !a.resolved).length;
  int get infoAlerts =>
      _alerts.where((a) => a.severity == 'info' && !a.resolved).length;

  /// Alertas resueltas hoy
  int get resolvedToday {
    final today = DateTime.now();
    return _alerts.where((a) {
      if (!a.resolved || a.resolvedAt == null) return false;
      final resolvedDate = a.resolvedAt!;
      return resolvedDate.year == today.year &&
          resolvedDate.month == today.month &&
          resolvedDate.day == today.day;
    }).length;
  }

  /// Inicializar provider cargando datos desde MockData
  Future<void> initialize() async {
    _alerts = List.from(MockData.alerts);
    _buildAlertRows(); // Construir rows para PlutoGrid
    notifyListeners();
  }

  /// Construir PlutoRows para PlutoGrid
  void _buildAlertRows() {
    alertRows.clear();

    for (Alert alert in _alerts) {
      alertRows.add(PlutoRow(cells: {
        'id': PlutoCell(value: alert.id),
        'severity': PlutoCell(value: alert.severity),
        'type': PlutoCell(value: alert.type),
        'deviceId': PlutoCell(value: alert.deviceId),
        'location': PlutoCell(value: ''), // Se calcula en renderer
        'message': PlutoCell(value: alert.message),
        'timestamp': PlutoCell(value: alert.timestamp),
        'resolved': PlutoCell(value: alert.resolved),
        'resolvedAt': PlutoCell(value: alert.resolvedAt),
        'resolvedBy': PlutoCell(value: alert.resolvedBy ?? ''),
        'notes': PlutoCell(value: alert.notes ?? ''),
        'acciones': PlutoCell(value: ''), // Columna de acciones
        '_objeto': PlutoCell(value: alert), // Objeto completo oculto
      }));
    }
  }

  /// Resolver alert
  Future<void> resolveAlert(String alertId,
      {String? resolvedBy, String? notes}) async {
    final index = _alerts.indexWhere((a) => a.id == alertId);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(
        resolved: true,
        resolvedAt: DateTime.now(),
        resolvedBy: resolvedBy ?? 'Admin',
        notes: notes,
      );
      _buildAlertRows(); // Reconstruir rows
      notifyListeners();
    }
  }

  /// Descartar/eliminar alert
  Future<void> dismissAlert(String alertId) async {
    _alerts.removeWhere((a) => a.id == alertId);
    _buildAlertRows(); // Reconstruir rows
    notifyListeners();
  }

  /// Crear nueva alert (simulada)
  Future<void> createAlert({
    required String deviceId,
    required String type,
    required String severity,
    required String message,
  }) async {
    final newAlert = Alert(
      id: 'alert_${DateTime.now().millisecondsSinceEpoch}',
      deviceId: deviceId,
      type: type,
      severity: severity,
      message: message,
      timestamp: DateTime.now(),
      resolved: false,
    );

    _alerts.insert(0, newAlert); // Agregar al inicio
    _buildAlertRows(); // Reconstruir rows
    notifyListeners();
  }

  /// Establecer filtro de severity
  void setSeverityFilter(String severity) {
    _severityFilter = severity;
    notifyListeners();
  }

  /// Establecer filtro de type
  void setTypeFilter(String type) {
    _typeFilter = type;
    notifyListeners();
  }

  /// Establecer filtro de status
  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  /// Limpiar todos los filtros
  void clearFilters() {
    _severityFilter = 'all';
    _typeFilter = 'all';
    _statusFilter = 'all';
    notifyListeners();
  }

  /// Obtener alert por ID
  Alert? getAlertById(String id) {
    try {
      return _alerts.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Obtener alerts por device
  List<Alert> getAlertsByDevice(String deviceId) {
    return _alerts.where((a) => a.deviceId == deviceId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  /// Obtener alerts críticas activas
  List<Alert> get criticalActiveAlerts {
    return _alerts
        .where((a) => a.severity == 'critical' && !a.resolved)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  /// Obtener alertas antiguas sin resolver (>24h)
  List<Alert> get oldUnresolvedAlerts {
    return _alerts.where((a) => !a.resolved && a.isOld).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}
