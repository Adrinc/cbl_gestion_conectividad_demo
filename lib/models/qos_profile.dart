/// QoS Profile Model - Quality of Service Profile
/// Defines bandwidth policies and service tiers
class QoSProfile {
  final String id;
  final String name; // 'Residential Standard', 'Business Premium', etc.
  final String tier; // 'residential' | 'business'
  final int downloadLimit; // Mbps
  final int uploadLimit; // Mbps
  final String priority; // 'low' | 'medium' | 'high' | 'critical'
  final int maxDevices;
  final bool trafficShaping;
  final String? description;

  QoSProfile({
    required this.id,
    required this.name,
    required this.tier,
    required this.downloadLimit,
    required this.uploadLimit,
    required this.priority,
    required this.maxDevices,
    this.trafficShaping = false,
    this.description,
  });

  /// Get tier label in Spanish
  String get tierLabel {
    switch (tier) {
      case 'residential':
        return 'Residencial';
      case 'business':
        return 'Empresarial';
      default:
        return 'Desconocido';
    }
  }

  /// Get priority label in Spanish
  String get priorityLabel {
    switch (priority) {
      case 'low':
        return 'Baja';
      case 'medium':
        return 'Media';
      case 'high':
        return 'Alta';
      case 'critical':
        return 'Crítica';
      default:
        return 'Desconocido';
    }
  }

  /// Get download limit formatted
  String get downloadLimitFormatted {
    if (downloadLimit >= 1000) {
      return '${(downloadLimit / 1000).toStringAsFixed(1)} Gbps';
    }
    return '$downloadLimit Mbps';
  }

  /// Get upload limit formatted
  String get uploadLimitFormatted {
    if (uploadLimit >= 1000) {
      return '${(uploadLimit / 1000).toStringAsFixed(1)} Gbps';
    }
    return '$uploadLimit Mbps';
  }

  /// Get full bandwidth description
  String get bandwidthDescription {
    return '$downloadLimitFormatted / $uploadLimitFormatted';
  }

  /// Check if enterprise tier
  bool get isEnterprise => tier == 'business';

  /// CopyWith method
  QoSProfile copyWith({
    String? id,
    String? name,
    String? tier,
    int? downloadLimit,
    int? uploadLimit,
    String? priority,
    int? maxDevices,
    bool? trafficShaping,
    String? description,
  }) {
    return QoSProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      tier: tier ?? this.tier,
      downloadLimit: downloadLimit ?? this.downloadLimit,
      uploadLimit: uploadLimit ?? this.uploadLimit,
      priority: priority ?? this.priority,
      maxDevices: maxDevices ?? this.maxDevices,
      trafficShaping: trafficShaping ?? this.trafficShaping,
      description: description ?? this.description,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tier': tier,
      'downloadLimit': downloadLimit,
      'uploadLimit': uploadLimit,
      'priority': priority,
      'maxDevices': maxDevices,
      'trafficShaping': trafficShaping,
      'description': description,
    };
  }

  /// Create from JSON
  factory QoSProfile.fromJson(Map<String, dynamic> json) {
    return QoSProfile(
      id: json['id'],
      name: json['name'],
      tier: json['tier'],
      downloadLimit: json['downloadLimit'],
      uploadLimit: json['uploadLimit'],
      priority: json['priority'],
      maxDevices: json['maxDevices'],
      trafficShaping: json['trafficShaping'] ?? false,
      description: json['description'],
    );
  }
}
