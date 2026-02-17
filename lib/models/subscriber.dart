/// Subscriber Model - Customer/Client
/// Represents customers subscribing to network services
class Subscriber {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String accountStatus; // 'active' | 'suspended' | 'limited'
  final String servicePlan; // 'Residencial Básico', 'Empresarial Premium', etc.
  final int bandwidthLimit; // Mbps
  final List<String> deviceIds; // Assigned devices
  final DateTime createdAt;
  final String? billingAddress;
  final String? notes;
  final String? avatarPath; // Avatar image path

  Subscriber({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.accountStatus,
    required this.servicePlan,
    required this.bandwidthLimit,
    required this.deviceIds,
    required this.createdAt,
    this.billingAddress,
    this.notes,
    this.avatarPath,
  });

  /// Get account status label
  String get accountStatusLabel {
    switch (accountStatus) {
      case 'active':
        return 'Activo';
      case 'suspended':
        return 'Suspendido';
      case 'limited':
        return 'Limitado';
      default:
        return 'Desconocido';
    }
  }

  /// Get service tier
  String get serviceTier {
    if (servicePlan.toLowerCase().contains('empresarial') ||
        servicePlan.toLowerCase().contains('business')) {
      return 'business';
    }
    return 'residential';
  }

  /// Get device count
  int get deviceCount => deviceIds.length;

  /// Check if subscriber has devices
  bool get hasDevices => deviceIds.isNotEmpty;

  /// CopyWith method
  Subscriber copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? accountStatus,
    String? servicePlan,
    int? bandwidthLimit,
    List<String>? deviceIds,
    DateTime? createdAt,
    String? billingAddress,
    String? notes,
    String? avatarPath,
  }) {
    return Subscriber(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      accountStatus: accountStatus ?? this.accountStatus,
      servicePlan: servicePlan ?? this.servicePlan,
      bandwidthLimit: bandwidthLimit ?? this.bandwidthLimit,
      deviceIds: deviceIds ?? this.deviceIds,
      createdAt: createdAt ?? this.createdAt,
      billingAddress: billingAddress ?? this.billingAddress,
      notes: notes ?? this.notes,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'accountStatus': accountStatus,
      'servicePlan': servicePlan,
      'bandwidthLimit': bandwidthLimit,
      'deviceIds': deviceIds,
      'createdAt': createdAt.toIso8601String(),
      'billingAddress': billingAddress,
      'notes': notes,
      'avatarPath': avatarPath,
    };
  }

  /// Create from JSON
  factory Subscriber.fromJson(Map<String, dynamic> json) {
    return Subscriber(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      accountStatus: json['accountStatus'],
      servicePlan: json['servicePlan'],
      bandwidthLimit: json['bandwidthLimit'],
      deviceIds: List<String>.from(json['deviceIds'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      billingAddress: json['billingAddress'],
      notes: json['notes'],
      avatarPath: json['avatarPath'],
    );
  }
}
