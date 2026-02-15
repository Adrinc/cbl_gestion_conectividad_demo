import 'package:flutter/foundation.dart';

class SettingsProvider extends ChangeNotifier {
  // Network Settings
  String _defaultQoSProfile = 'residential_standard';
  double _latencyThreshold = 100.0; // ms
  double _packetLossThreshold = 5.0; // %
  double _uptimeThreshold = 95.0; // %
  int _mapRefreshInterval = 30; // seconds

  // Display Settings
  String _mapTileProvider = 'osm'; // osm, osm_humanitarian, satellite
  bool _showDeviceKpi = true;
  bool _showNetworkHealthKpi = true;
  bool _showAlertsKpi = true;
  bool _showLocationKpi = true;

  // Integration Settings (locked, just for display)
  String _apiEndpoint = 'https://api.uyfi.example.com/v1';
  String _webhookUrl = 'https://webhook.example.com/events';

  // Getters
  String get defaultQoSProfile => _defaultQoSProfile;
  double get latencyThreshold => _latencyThreshold;
  double get packetLossThreshold => _packetLossThreshold;
  double get uptimeThreshold => _uptimeThreshold;
  int get mapRefreshInterval => _mapRefreshInterval;
  String get mapTileProvider => _mapTileProvider;
  bool get showDeviceKpi => _showDeviceKpi;
  bool get showNetworkHealthKpi => _showNetworkHealthKpi;
  bool get showAlertsKpi => _showAlertsKpi;
  bool get showLocationKpi => _showLocationKpi;
  String get apiEndpoint => _apiEndpoint;
  String get webhookUrl => _webhookUrl;

  // Get tile URL based on provider
  String get tileUrlTemplate {
    switch (_mapTileProvider) {
      case 'osm':
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
      case 'osm_humanitarian':
        return 'https://tile.openstreetmap.fr/hot/{z}/{x}/{y}.png';
      case 'satellite':
        // Esri World Imagery - Public tiles, no API key required for demos
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      default:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  String get tileProviderName {
    switch (_mapTileProvider) {
      case 'osm':
        return 'OpenStreetMap Standard';
      case 'osm_humanitarian':
        return 'OpenStreetMap Humanitarian';
      case 'satellite':
        return 'Esri World Imagery (Satellite)';
      default:
        return 'OpenStreetMap Standard';
    }
  }

  // Setters
  void setDefaultQoSProfile(String profile) {
    _defaultQoSProfile = profile;
    notifyListeners();
  }

  void setLatencyThreshold(double value) {
    _latencyThreshold = value;
    notifyListeners();
  }

  void setPacketLossThreshold(double value) {
    _packetLossThreshold = value;
    notifyListeners();
  }

  void setUptimeThreshold(double value) {
    _uptimeThreshold = value;
    notifyListeners();
  }

  void setMapRefreshInterval(int seconds) {
    _mapRefreshInterval = seconds;
    notifyListeners();
  }

  void setMapTileProvider(String provider) {
    _mapTileProvider = provider;
    notifyListeners();
  }

  void setShowDeviceKpi(bool value) {
    _showDeviceKpi = value;
    notifyListeners();
  }

  void setShowNetworkHealthKpi(bool value) {
    _showNetworkHealthKpi = value;
    notifyListeners();
  }

  void setShowAlertsKpi(bool value) {
    _showAlertsKpi = value;
    notifyListeners();
  }

  void setShowLocationKpi(bool value) {
    _showLocationKpi = value;
    notifyListeners();
  }

  // Reset to defaults
  void resetToDefaults() {
    _defaultQoSProfile = 'residential_standard';
    _latencyThreshold = 100.0;
    _packetLossThreshold = 5.0;
    _uptimeThreshold = 95.0;
    _mapRefreshInterval = 30;
    _mapTileProvider = 'osm';
    _showDeviceKpi = true;
    _showNetworkHealthKpi = true;
    _showAlertsKpi = true;
    _showLocationKpi = true;
    notifyListeners();
  }

  // Initialize (for consistency with other providers)
  Future<void> initialize() async {
    // Settings are already initialized with defaults
    // Could load from SharedPreferences here if needed
    notifyListeners();
  }
}
