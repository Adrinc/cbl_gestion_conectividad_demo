import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/data/mock_data.dart';
import 'package:uyfi_network_intelligence/models/models.dart';

/// Provider para analytics y métricas de red
/// Calcula Network Health Score, métricas agregadas, datos para charts
class AnalyticsProvider extends ChangeNotifier {
  NetworkMetrics? _currentMetrics;
  List<NetworkMetrics> _historicalMetrics = [];

  Timer? _refreshTimer;
  final Duration _refreshInterval =
      const Duration(seconds: 60); // Actualizar cada 60s

  // Getters
  NetworkMetrics? get currentMetrics => _currentMetrics;
  List<NetworkMetrics> get historicalMetrics => _historicalMetrics;

  /// Inicializar provider y comenzar actualización periódica
  Future<void> initialize() async {
    await _calculateCurrentMetrics();
    _generateHistoricalMetrics();
    _startPeriodicRefresh();
  }

  /// Calcular métricas actuales desde MockData
  Future<void> _calculateCurrentMetrics() async {
    _currentMetrics = MockData.getCurrentMetrics();
    notifyListeners();
  }

  /// Generar métricas históricas simuladas (últimas 24 horas)
  void _generateHistoricalMetrics() {
    _historicalMetrics.clear();
    final now = DateTime.now();

    // Generar 24 puntos de datos (uno por hora)
    for (int i = 23; i >= 0; i--) {
      final timestamp = now.subtract(Duration(hours: i));

      // Simular variaciones realistas basadas en la hora del día
      final hour = timestamp.hour;
      double loadFactor = 1.0;

      // Horas pico (8-10 AM, 6-10 PM)
      if ((hour >= 8 && hour <= 10) || (hour >= 18 && hour <= 22)) {
        loadFactor = 1.2; // 20% más carga
      }
      // Horas valle (1-6 AM)
      else if (hour >= 1 && hour <= 6) {
        loadFactor = 0.7; // 30% menos carga
      }

      // Calcular métricas simuladas
      final baseMetrics = MockData.getCurrentMetrics();
      final adjustedLatency = baseMetrics.averageLatency * loadFactor;
      final adjustedThroughput = baseMetrics.averageThroughput / loadFactor;

      // Simular pequeñas fluctuaciones aleatorias
      final random = (i * 17) % 10 / 100; // Pseudo-random entre 0-0.1
      final healthScore =
          (baseMetrics.networkHealthScore * (1 - random)).clamp(0.0, 100.0);

      _historicalMetrics.add(NetworkMetrics(
        totalDevices: baseMetrics.totalDevices,
        onlineDevices: baseMetrics.onlineDevices,
        offlineDevices: baseMetrics.offlineDevices,
        degradedDevices: baseMetrics.degradedDevices,
        averageLatency: adjustedLatency,
        averageThroughput: adjustedThroughput,
        networkHealthScore: healthScore,
        activeAlerts: baseMetrics.activeAlerts,
        criticalAlerts: baseMetrics.criticalAlerts,
        timestamp: timestamp,
      ));
    }
  }

  /// Iniciar actualización periódica de métricas
  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) async {
      await _calculateCurrentMetrics();
      _updateHistoricalMetrics();
    });
  }

  /// Agregar nuevo punto de datos histórico
  void _updateHistoricalMetrics() {
    if (_currentMetrics != null) {
      _historicalMetrics.add(_currentMetrics!);

      // Mantener solo últimas 24 horas
      if (_historicalMetrics.length > 24) {
        _historicalMetrics.removeAt(0);
      }

      notifyListeners();
    }
  }

  /// Refrescar métricas manualmente
  Future<void> refresh() async {
    await _calculateCurrentMetrics();
    _updateHistoricalMetrics();
  }

  /// Obtener métricas de últimas N horas
  List<NetworkMetrics> getMetricsLastHours(int hours) {
    if (hours >= _historicalMetrics.length) {
      return _historicalMetrics;
    }
    return _historicalMetrics.sublist(_historicalMetrics.length - hours);
  }

  /// Calcular tendencia de health score (positiva/negativa/neutral)
  String get healthScoreTrend {
    if (_historicalMetrics.length < 2) return 'neutral';

    final recent = _historicalMetrics.last.networkHealthScore;
    final previous =
        _historicalMetrics[_historicalMetrics.length - 2].networkHealthScore;
    final diff = recent - previous;

    if (diff > 2.0) return 'up';
    if (diff < -2.0) return 'down';
    return 'neutral';
  }

  /// Calcular tendencia de latencia
  String get latencyTrend {
    if (_historicalMetrics.length < 2) return 'neutral';

    final recent = _historicalMetrics.last.averageLatency;
    final previous =
        _historicalMetrics[_historicalMetrics.length - 2].averageLatency;
    final diff = recent - previous;

    if (diff > 5.0) return 'up'; // Empeoró (más latencia)
    if (diff < -5.0) return 'down'; // Mejoró (menos latencia)
    return 'neutral';
  }

  /// Calcular promedio de health score últimas N horas
  double getAverageHealthScore(int hours) {
    final metrics = getMetricsLastHours(hours);
    if (metrics.isEmpty) return 0.0;

    final sum = metrics.fold(0.0, (sum, m) => sum + m.networkHealthScore);
    return sum / metrics.length;
  }

  /// Calcular promedio de latencia últimas N horas
  double getAverageLatency(int hours) {
    final metrics = getMetricsLastHours(hours);
    if (metrics.isEmpty) return 0.0;

    final sum = metrics.fold(0.0, (sum, m) => sum + m.averageLatency);
    return sum / metrics.length;
  }

  /// Calcular promedio de throughput últimas N horas
  double getAverageThroughput(int hours) {
    final metrics = getMetricsLastHours(hours);
    if (metrics.isEmpty) return 0.0;

    final sum = metrics.fold(0.0, (sum, m) => sum + m.averageThroughput);
    return sum / metrics.length;
  }

  /// Detectar pico de uso (hora con mayor throughput)
  Map<String, dynamic>? getPeakUsageTime() {
    if (_historicalMetrics.isEmpty) return null;

    NetworkMetrics? peak;
    for (final metric in _historicalMetrics) {
      if (peak == null || metric.averageThroughput > peak.averageThroughput) {
        peak = metric;
      }
    }

    return {
      'timestamp': peak?.timestamp,
      'throughput': peak?.averageThroughput,
      'hour': peak?.timestamp.hour,
    };
  }

  /// Detectar valle de uso (hora con menor throughput)
  Map<String, dynamic>? getLowestUsageTime() {
    if (_historicalMetrics.isEmpty) return null;

    NetworkMetrics? lowest;
    for (final metric in _historicalMetrics) {
      if (lowest == null ||
          metric.averageThroughput < lowest.averageThroughput) {
        lowest = metric;
      }
    }

    return {
      'timestamp': lowest?.timestamp,
      'throughput': lowest?.averageThroughput,
      'hour': lowest?.timestamp.hour,
    };
  }

  /// Obtener datos para chart de latencia (últimas N horas)
  List<Map<String, dynamic>> getLatencyChartData(int hours) {
    final metrics = getMetricsLastHours(hours);
    return metrics
        .map((m) => {
              'timestamp': m.timestamp,
              'latency': m.averageLatency,
            })
        .toList();
  }

  /// Obtener datos para chart de throughput (últimas N horas)
  List<Map<String, dynamic>> getThroughputChartData(int hours) {
    final metrics = getMetricsLastHours(hours);
    return metrics
        .map((m) => {
              'timestamp': m.timestamp,
              'throughput': m.averageThroughput,
            })
        .toList();
  }

  /// Obtener datos para chart de health score (últimas N horas)
  List<Map<String, dynamic>> getHealthScoreChartData(int hours) {
    final metrics = getMetricsLastHours(hours);
    return metrics
        .map((m) => {
              'timestamp': m.timestamp,
              'healthScore': m.networkHealthScore,
            })
        .toList();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
