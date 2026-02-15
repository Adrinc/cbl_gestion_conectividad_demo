/// Alert Model - Network Event/Incident
/// Represents network alerts and incidents requiring attention
class Alert {
  final String id;
  final String deviceId;
  final String
      type; // 'offline' | 'high_latency' | 'bandwidth_exceeded' | 'firmware_update' | 'security'
  final String severity; // 'info' | 'warning' | 'critical'
  final String message;
  final DateTime timestamp;
  final bool resolved;
  final DateTime? resolvedAt;
  final String? resolvedBy;
  final String? notes;

  Alert({
    required this.id,
    required this.deviceId,
    required this.type,
    required this.severity,
    required this.message,
    required this.timestamp,
    this.resolved = false,
    this.resolvedAt,
    this.resolvedBy,
    this.notes,
  });

  /// Get alert type label in Spanish
  String get typeLabel {
    switch (type) {
      case 'offline':
        return 'Dispositivo Fuera de Línea';
      case 'high_latency':
        return 'Latencia Alta';
      case 'bandwidth_exceeded':
        return 'Ancho de Banda Excedido';
      case 'firmware_update':
        return 'Actualización de Firmware';
      case 'security':
        return 'Evento de Seguridad';
      default:
        return 'Alerta General';
    }
  }

  /// Get severity label in Spanish
  String get severityLabel {
    switch (severity) {
      case 'info':
        return 'Información';
      case 'warning':
        return 'Advertencia';
      case 'critical':
        return 'Crítico';
      default:
        return 'Desconocido';
    }
  }

  /// Get alert icon
  String get icon {
    switch (severity) {
      case 'info':
        return 'info';
      case 'warning':
        return 'warning';
      case 'critical':
        return 'error';
      default:
        return 'notification_important';
    }
  }

  /// Get time elapsed since alert
  String getTimeElapsed() {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Ahora mismo';
    if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} min';
    }
    if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} h';
    }
    return 'Hace ${difference.inDays} días';
  }

  /// Check if alert is old (>24 hours)
  bool get isOld {
    return DateTime.now().difference(timestamp).inHours > 24;
  }

  /// CopyWith method
  Alert copyWith({
    String? id,
    String? deviceId,
    String? type,
    String? severity,
    String? message,
    DateTime? timestamp,
    bool? resolved,
    DateTime? resolvedAt,
    String? resolvedBy,
    String? notes,
  }) {
    return Alert(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      resolved: resolved ?? this.resolved,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolvedBy: resolvedBy ?? this.resolvedBy,
      notes: notes ?? this.notes,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'deviceId': deviceId,
      'type': type,
      'severity': severity,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'resolved': resolved,
      'resolvedAt': resolvedAt?.toIso8601String(),
      'resolvedBy': resolvedBy,
      'notes': notes,
    };
  }

  /// Create from JSON
  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'],
      deviceId: json['deviceId'],
      type: json['type'],
      severity: json['severity'],
      message: json['message'],
      timestamp: DateTime.parse(json['timestamp']),
      resolved: json['resolved'] ?? false,
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.parse(json['resolvedAt'])
          : null,
      resolvedBy: json['resolvedBy'],
      notes: json['notes'],
    );
  }
}
