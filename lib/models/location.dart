/// Location Model - Physical Site
/// Represents geographical locations where devices are deployed
class Location {
  final String id;
  final String name; // 'Ciudad de México', 'Madrid', etc.
  final String country;
  final double latitude;
  final double longitude;
  final int deviceCount;
  final int activeCount;
  final int offlineCount;
  final String timezone; // 'America/Mexico_City', 'Europe/Madrid', etc.
  final String? address;

  Location({
    required this.id,
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.deviceCount,
    required this.activeCount,
    required this.offlineCount,
    required this.timezone,
    this.address,
  });

  /// Get degraded device count
  int get degradedCount => deviceCount - activeCount - offlineCount;

  /// Get health percentage
  double get healthPercentage {
    if (deviceCount == 0) return 0;
    return (activeCount / deviceCount * 100).clamp(0, 100);
  }

  /// Get location size category
  String get sizeCategory {
    if (deviceCount >= 30) return 'large';
    if (deviceCount >= 20) return 'medium';
    return 'small';
  }

  /// Get display name with country
  String get fullName => '$name, $country';

  /// CopyWith method
  Location copyWith({
    String? id,
    String? name,
    String? country,
    double? latitude,
    double? longitude,
    int? deviceCount,
    int? activeCount,
    int? offlineCount,
    String? timezone,
    String? address,
  }) {
    return Location(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      deviceCount: deviceCount ?? this.deviceCount,
      activeCount: activeCount ?? this.activeCount,
      offlineCount: offlineCount ?? this.offlineCount,
      timezone: timezone ?? this.timezone,
      address: address ?? this.address,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'deviceCount': deviceCount,
      'activeCount': activeCount,
      'offlineCount': offlineCount,
      'timezone': timezone,
      'address': address,
    };
  }

  /// Create from JSON
  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'],
      name: json['name'],
      country: json['country'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      deviceCount: json['deviceCount'],
      activeCount: json['activeCount'],
      offlineCount: json['offlineCount'],
      timezone: json['timezone'],
      address: json['address'],
    );
  }
}
