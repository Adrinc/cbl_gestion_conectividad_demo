/// Device Model - CPE (Customer Premises Equipment)
/// Represents modems, routers, gateways in the network infrastructure
class Device {
  final String id;
  final String serial;
  final String mac;
  final String
      model; // 'Modem Fibra 200M', 'Router Wifi 6', 'Gateway Doble Banda', etc.
  final String type; // 'residential' | 'business'
  final String firmware; // e.g., 'v2.4.1'
  final String locationId;
  final String? subscriberId; // May not be assigned
  final String
      status; // 'online' | 'offline' | 'degraded' | 'suspended' | 'rebooting'
  final double latitude;
  final double longitude;
  final String? ipAddress;
  final DateTime? lastHeartbeat;
  final int uptimeSeconds; // Uptime in seconds
  final double signalStrength; // -100 to 0 dBm
  final double latency; // ms
  final double downloadSpeed; // Mbps
  final double uploadSpeed; // Mbps
  final double packetLoss; // %
  final int bandwidthLimit; // Mbps (0 = unlimited)
  final String? qosProfileId;
  final DateTime? lastReboot;
  final String? notes;

  Device({
    required this.id,
    required this.serial,
    required this.mac,
    required this.model,
    required this.type,
    required this.firmware,
    required this.locationId,
    this.subscriberId,
    required this.status,
    required this.latitude,
    required this.longitude,
    this.ipAddress,
    this.lastHeartbeat,
    required this.uptimeSeconds,
    required this.signalStrength,
    required this.latency,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.packetLoss,
    this.bandwidthLimit = 0,
    this.qosProfileId,
    this.lastReboot,
    this.notes,
  });

  /// Calculate uptime percentage (last 30 days)
  double get uptimePercentage {
    const thirtyDaysInSeconds = 30 * 24 * 60 * 60;
    return (uptimeSeconds / thirtyDaysInSeconds * 100).clamp(0, 100);
  }

  /// Get signal strength quality label
  String get signalQuality {
    if (signalStrength >= -50) return 'Excelente';
    if (signalStrength >= -60) return 'Muy Buena';
    if (signalStrength >= -70) return 'Buena';
    if (signalStrength >= -80) return 'Regular';
    return 'Débil';
  }

  /// Get latency quality label
  String get latencyQuality {
    if (latency < 20) return 'Excelente';
    if (latency < 50) return 'Buena';
    if (latency < 100) return 'Aceptable';
    return 'Pobre';
  }

  /// Check if device is healthy
  bool get isHealthy {
    return status == 'online' &&
        latency < 50 &&
        packetLoss < 1.0 &&
        signalStrength > -70;
  }

  /// Get status icon name
  String get statusIcon {
    switch (status) {
      case 'online':
        return 'check_circle';
      case 'offline':
        return 'cancel';
      case 'degraded':
        return 'warning';
      case 'suspended':
        return 'block';
      case 'rebooting':
        return 'refresh';
      default:
        return 'help_outline';
    }
  }

  /// CopyWith method for immutable updates
  Device copyWith({
    String? id,
    String? serial,
    String? mac,
    String? model,
    String? type,
    String? firmware,
    String? locationId,
    String? subscriberId,
    String? status,
    double? latitude,
    double? longitude,
    String? ipAddress,
    DateTime? lastHeartbeat,
    int? uptimeSeconds,
    double? signalStrength,
    double? latency,
    double? downloadSpeed,
    double? uploadSpeed,
    double? packetLoss,
    int? bandwidthLimit,
    String? qosProfileId,
    DateTime? lastReboot,
    String? notes,
  }) {
    return Device(
      id: id ?? this.id,
      serial: serial ?? this.serial,
      mac: mac ?? this.mac,
      model: model ?? this.model,
      type: type ?? this.type,
      firmware: firmware ?? this.firmware,
      locationId: locationId ?? this.locationId,
      subscriberId: subscriberId ?? this.subscriberId,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      ipAddress: ipAddress ?? this.ipAddress,
      lastHeartbeat: lastHeartbeat ?? this.lastHeartbeat,
      uptimeSeconds: uptimeSeconds ?? this.uptimeSeconds,
      signalStrength: signalStrength ?? this.signalStrength,
      latency: latency ?? this.latency,
      downloadSpeed: downloadSpeed ?? this.downloadSpeed,
      uploadSpeed: uploadSpeed ?? this.uploadSpeed,
      packetLoss: packetLoss ?? this.packetLoss,
      bandwidthLimit: bandwidthLimit ?? this.bandwidthLimit,
      qosProfileId: qosProfileId ?? this.qosProfileId,
      lastReboot: lastReboot ?? this.lastReboot,
      notes: notes ?? this.notes,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serial': serial,
      'mac': mac,
      'model': model,
      'type': type,
      'firmware': firmware,
      'locationId': locationId,
      'subscriberId': subscriberId,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'ipAddress': ipAddress,
      'lastHeartbeat': lastHeartbeat?.toIso8601String(),
      'uptimeSeconds': uptimeSeconds,
      'signalStrength': signalStrength,
      'latency': latency,
      'downloadSpeed': downloadSpeed,
      'uploadSpeed': uploadSpeed,
      'packetLoss': packetLoss,
      'bandwidthLimit': bandwidthLimit,
      'qosProfileId': qosProfileId,
      'lastReboot': lastReboot?.toIso8601String(),
      'notes': notes,
    };
  }

  /// Create from JSON
  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'],
      serial: json['serial'],
      mac: json['mac'],
      model: json['model'],
      type: json['type'],
      firmware: json['firmware'],
      locationId: json['locationId'],
      subscriberId: json['subscriberId'],
      status: json['status'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      ipAddress: json['ipAddress'],
      lastHeartbeat: json['lastHeartbeat'] != null
          ? DateTime.parse(json['lastHeartbeat'])
          : null,
      uptimeSeconds: json['uptimeSeconds'],
      signalStrength: json['signalStrength'],
      latency: json['latency'],
      downloadSpeed: json['downloadSpeed'],
      uploadSpeed: json['uploadSpeed'],
      packetLoss: json['packetLoss'],
      bandwidthLimit: json['bandwidthLimit'] ?? 0,
      qosProfileId: json['qosProfileId'],
      lastReboot: json['lastReboot'] != null
          ? DateTime.parse(json['lastReboot'])
          : null,
      notes: json['notes'],
    );
  }
}
