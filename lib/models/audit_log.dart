/// Audit Log Model - Activity Tracking
/// Records system actions for auditing purposes
class AuditLog {
  final String id;
  final String
      action; // 'device_suspended', 'qos_changed', 'device_rebooted', etc.
  final String? deviceId;
  final String? subscriberId;
  final String performedBy; // 'Admin', 'System', user name, etc.
  final DateTime timestamp;
  final Map<String, dynamic>? details;

  AuditLog({
    required this.id,
    required this.action,
    this.deviceId,
    this.subscriberId,
    required this.performedBy,
    required this.timestamp,
    this.details,
  });

  /// Get action label in Spanish
  String get actionLabel {
    switch (action) {
      case 'device_suspended':
        return 'Dispositivo Suspendido';
      case 'device_reactivated':
        return 'Dispositivo Reactivado';
      case 'device_rebooted':
        return 'Dispositivo Reiniciado';
      case 'qos_changed':
        return 'QoS Modificado';
      case 'bandwidth_limited':
        return 'Ancho de Banda Limitado';
      case 'subscriber_created':
        return 'Suscriptor Creado';
      case 'subscriber_updated':
        return 'Suscriptor Actualizado';
      case 'alert_resolved':
        return 'Alerta Resuelta';
      case 'device_assigned':
        return 'Dispositivo Asignado';
      case 'device_unassigned':
        return 'Dispositivo Desasignado';
      case 'firmware_updated':
        return 'Firmware Actualizado';
      default:
        return action.replaceAll('_', ' ').toUpperCase();
    }
  }

  /// Get time elapsed since action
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

  /// Get action category
  String get actionCategory {
    if (action.contains('device')) return 'device';
    if (action.contains('subscriber')) return 'subscriber';
    if (action.contains('qos')) return 'qos';
    if (action.contains('alert')) return 'alert';
    return 'system';
  }

  /// Get action icon
  String get icon {
    switch (actionCategory) {
      case 'device':
        return 'router';
      case 'subscriber':
        return 'person';
      case 'qos':
        return 'network_check';
      case 'alert':
        return 'notifications';
      default:
        return 'settings';
    }
  }

  /// CopyWith method
  AuditLog copyWith({
    String? id,
    String? action,
    String? deviceId,
    String? subscriberId,
    String? performedBy,
    DateTime? timestamp,
    Map<String, dynamic>? details,
  }) {
    return AuditLog(
      id: id ?? this.id,
      action: action ?? this.action,
      deviceId: deviceId ?? this.deviceId,
      subscriberId: subscriberId ?? this.subscriberId,
      performedBy: performedBy ?? this.performedBy,
      timestamp: timestamp ?? this.timestamp,
      details: details ?? this.details,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action,
      'deviceId': deviceId,
      'subscriberId': subscriberId,
      'performedBy': performedBy,
      'timestamp': timestamp.toIso8601String(),
      'details': details,
    };
  }

  /// Create from JSON
  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'],
      action: json['action'],
      deviceId: json['deviceId'],
      subscriberId: json['subscriberId'],
      performedBy: json['performedBy'],
      timestamp: DateTime.parse(json['timestamp']),
      details: json['details'],
    );
  }
}
