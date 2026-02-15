/// Network Metrics Model - Aggregated Network Statistics
/// Real-time network performance metrics
class NetworkMetrics {
  final int totalDevices;
  final int onlineDevices;
  final int offlineDevices;
  final int degradedDevices;
  final double averageLatency; // ms
  final double averageThroughput; // Mbps
  final double networkHealthScore; // 0-100%
  final int activeAlerts;
  final int criticalAlerts;
  final DateTime timestamp;

  NetworkMetrics({
    required this.totalDevices,
    required this.onlineDevices,
    required this.offlineDevices,
    required this.degradedDevices,
    required this.averageLatency,
    required this.averageThroughput,
    required this.networkHealthScore,
    required this.activeAlerts,
    required this.criticalAlerts,
    required this.timestamp,
  });

  /// Get suspended devices count
  int get suspendedDevices =>
      totalDevices - onlineDevices - offlineDevices - degradedDevices;

  /// Get online percentage
  double get onlinePercentage {
    if (totalDevices == 0) return 0;
    return (onlineDevices / totalDevices * 100).clamp(0, 100);
  }

  /// Get offline percentage
  double get offlinePercentage {
    if (totalDevices == 0) return 0;
    return (offlineDevices / totalDevices * 100).clamp(0, 100);
  }

  /// Get degraded percentage
  double get degradedPercentage {
    if (totalDevices == 0) return 0;
    return (degradedDevices / totalDevices * 100).clamp(0, 100);
  }

  /// Get health status label
  String get healthStatusLabel {
    if (networkHealthScore >= 90) return 'Excelente';
    if (networkHealthScore >= 75) return 'Bueno';
    if (networkHealthScore >= 60) return 'Aceptable';
    if (networkHealthScore >= 40) return 'Deficiente';
    return 'Crítico';
  }

  /// Get latency quality label
  String get latencyQualityLabel {
    if (averageLatency < 20) return 'Excelente';
    if (averageLatency < 50) return 'Buena';
    if (averageLatency < 100) return 'Aceptable';
    return 'Pobre';
  }

  /// Get average throughput formatted
  String get averageThroughputFormatted {
    if (averageThroughput >= 1000) {
      return '${(averageThroughput / 1000).toStringAsFixed(2)} Gbps';
    }
    return '${averageThroughput.toStringAsFixed(0)} Mbps';
  }

  /// Check if network has critical issues
  bool get hasCriticalIssues {
    return criticalAlerts > 0 || networkHealthScore < 60 || offlineDevices > 5;
  }

  /// CopyWith method
  NetworkMetrics copyWith({
    int? totalDevices,
    int? onlineDevices,
    int? offlineDevices,
    int? degradedDevices,
    double? averageLatency,
    double? averageThroughput,
    double? networkHealthScore,
    int? activeAlerts,
    int? criticalAlerts,
    DateTime? timestamp,
  }) {
    return NetworkMetrics(
      totalDevices: totalDevices ?? this.totalDevices,
      onlineDevices: onlineDevices ?? this.onlineDevices,
      offlineDevices: offlineDevices ?? this.offlineDevices,
      degradedDevices: degradedDevices ?? this.degradedDevices,
      averageLatency: averageLatency ?? this.averageLatency,
      averageThroughput: averageThroughput ?? this.averageThroughput,
      networkHealthScore: networkHealthScore ?? this.networkHealthScore,
      activeAlerts: activeAlerts ?? this.activeAlerts,
      criticalAlerts: criticalAlerts ?? this.criticalAlerts,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'totalDevices': totalDevices,
      'onlineDevices': onlineDevices,
      'offlineDevices': offlineDevices,
      'degradedDevices': degradedDevices,
      'averageLatency': averageLatency,
      'averageThroughput': averageThroughput,
      'networkHealthScore': networkHealthScore,
      'activeAlerts': activeAlerts,
      'criticalAlerts': criticalAlerts,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create from JSON
  factory NetworkMetrics.fromJson(Map<String, dynamic> json) {
    return NetworkMetrics(
      totalDevices: json['totalDevices'],
      onlineDevices: json['onlineDevices'],
      offlineDevices: json['offlineDevices'],
      degradedDevices: json['degradedDevices'],
      averageLatency: json['averageLatency'],
      averageThroughput: json['averageThroughput'],
      networkHealthScore: json['networkHealthScore'],
      activeAlerts: json['activeAlerts'],
      criticalAlerts: json['criticalAlerts'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
