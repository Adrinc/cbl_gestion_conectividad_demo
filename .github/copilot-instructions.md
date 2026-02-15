# Copilot Instructions for UYFI – Unified Network Intelligence

## ⚠️ REGLA CRÍTICA - NUNCA EJECUTAR EN WINDOWS
**NUNCA ejecutar la aplicación en Windows con `flutter run -d windows`.**
**Esta es una aplicación WEB. Siempre usar Chrome: `flutter run -d chrome`**
**NO usar: `flutter run -d windows`, `flutter run -d macos`, `flutter run -d linux`**

## Project Overview
**UYFI – Unified Network Intelligence** is a professional SaaS platform demo for connectivity infrastructure management. Built for ISPs, carriers, and enterprises managing distributed CPE (modems, routers, gateways) across multiple locations. Features real-time network monitoring, geographic device visualization, bandwidth orchestration, QoS management, and subscriber control. Built with Flutter, Provider state management, flutter_map (OpenStreetMap), PlutoGrid tables, Syncfusion charts, and enterprise-grade UI. **This is a pure demo application with hardcoded data - NO backend connections, NO authentication, NO data persistence.**

**Purpose**: Demonstrate CBLuna's capabilities in creating sophisticated network infrastructure management platforms for ISPs and enterprises requiring multi-location connectivity control.

**Demo Context**: A global ISP/carrier managing **120 CPE devices** distributed across **6 international locations** (Ciudad de México, Monterrey, Madrid, Miami, Bogotá, Los Ángeles), serving subscribers with real-time monitoring, QoS orchestration, and network optimization during fiscal year 2026.

## Architecture Patterns

### Page Structure & Modularity
- **Page Organization**: Each page has its own folder under `lib/pages/`
- **Page-Specific Widgets**: Each page folder contains its own `widgets/` subfolder for modular components
  - Example: `lib/pages/network_map/widgets/device_marker.dart`, `lib/pages/devices/widgets/device_form.dart`
  - This keeps pages under 700 lines by extracting complex components
- **Global Widgets**: Shared components (Sidebar, Header, Navbar, Map widgets) live in `lib/widgets/`
- **Folder Structure**:
  - `lib/pages/network_map/` → `network_map_page.dart` + `widgets/` subfolder
  - `lib/pages/devices/` → `devices_page.dart` + `widgets/` subfolder
  - `lib/widgets/` → Sidebar, Header, Navbar, MapOverlay (used across all pages)
- **Navigation**: No transition animations when switching pages via sidebar (use `NoTransitionPage` or `pageBuilder` with zero duration)

### State Management
- **Provider Pattern**: Uses `provider: ^6.1.1` for dependency injection and state management
- **Key Providers** (in `lib/providers/`):
  - `NavigationProvider()`: Handles navigation between pages
  - `ThemeProvider()`: Manages light/dark mode toggle
  - `DeviceProvider()`: Manages CPE devices CRUD operations (in-memory) - Status updates are reactive
  - `SubscriberProvider()`: Manages subscribers and service assignments
  - `LocationProvider()`: Manages physical locations with geolocation
  - `AlertProvider()`: Manages network alerts and incidents
  - `QoSProfileProvider()`: Manages QoS profiles and bandwidth policies
  - `AnalyticsProvider()`: Aggregates real-time metrics and KPIs
  - Demo-specific providers for temporary UI state only
- **Reactive Updates**: Changes to device status (Suspend, Reboot, Limit BW) trigger `notifyListeners()` → Map markers and KPIs update instantly
- **Setup**: Providers are registered in `main()` via `MultiProvider` before app initialization
- Reference: [lib/main.dart](lib/main.dart)

### Routing
- **Router**: `go_router: ^14.8.1` for declarative navigation
- **Key Config**: Single router file at [lib/router/router.dart](lib/router/router.dart)
- **URL Strategy**: Uses `url_strategy: ^0.2.0` to remove `#` from web URLs (configured in `main()`)
- **No Authentication**: Direct access to all pages - no login required
- **No Transition Animations**: Use `NoTransitionPage` or custom `pageBuilder` with `Duration.zero` for instant page switching
- **Navigation Implementation**:
  - **Sidebar (Desktop)**: Uses `context.go(route)` + `navigationProvider.setCurrentRoute(route)` in `SidebarItem`
  - **Mobile Navbar (Drawer)**: Uses `context.go(route)` + `Navigator.of(context).pop()` to close drawer after navigation
  - **CRITICAL**: Always use BOTH `context.go()` for actual navigation AND provider update for UI state sync
- Routes:
  - `/` → Network Map (landing page - interactive map with device markers)
  - `/devices` → Device Management (PlutoGrid on desktop, Cards on mobile)
  - `/subscribers` → Subscriber Management (subscriber-device relationships)
  - `/monitoring` → Real-time Monitoring (live metrics, latency, throughput)
  - `/qos` → QoS & Bandwidth (policies, profiles, bandwidth control)
  - `/alerts` → Alerts & Incidents (network events, critical alerts)
  - `/analytics` → Network Analytics (consumption, health score, trends)
  - `/audit` → Audit Log (basic activity tracking)
  - `/settings` → Settings (system configuration)
  - External redirect: Exit button opens `https://cbluna.com/` in same window

### Theme System
- **Enterprise Network Platform Theme**: Professional ISP/carrier platform aesthetic (Stripe + Datadog + Cisco style - NOT hacker NOC)
- **Color Palette**:
  - **Light Mode**:
    - Primary: `#1E3A8A` (Deep institutional blue - structure/trust)
    - Primary Hover: `#1D4ED8`
    - Secondary: `#0EA5E9` (Bright blue - interactivity/connectivity)
    - Secondary Hover: `#0284C7`
    - Accent: `#8B5CF6` (Elegant purple - AI/optimization)
    - Success: `#059669` (Elegant green - healthy/online)
    - Warning: `#F59E0B` (Soft amber - warning/degraded)
    - Error: `#DC2626` (Controlled red - critical/offline)
    - Neutral: `#64748B` (Gray - pending/inactive)
    - Background: `#F8FAFC` (Light gray)
    - Surface: `#FFFFFF` (White)
    - Border: `#E2E8F0` (Light border)
    - Text Primary: `#0F172A` (Dark blue-gray)
    - Text Secondary: `#475569` (Medium gray)
    - Text Disabled: `#94A3B8` (Light gray)
  - **Dark Mode**:
    - Primary: `#3B82F6` (Bright blue)
    - Primary Hover: `#60A5FA`
    - Secondary: `#06B6D4` (Cyan - connectivity)
    - Secondary Hover: `#0891B2`
    - Accent: `#A78BFA` (Light purple - AI)
    - Success: `#10B981` (Light green - online)
    - Warning: `#FBBF24` (Bright amber - warning)
    - Error: `#EF4444` (Red - critical)
    - Neutral: `#94A3B8` (Gray)
    - Background: `#0F172A` (Deep dark blue)
    - Surface: `#1E293B` (Slate)
    - Border: `#334155` (Dark border)
    - Text Primary: `#F1F5F9` (Off-white)
    - Text Secondary: `#94A3B8` (Light gray)
    - Text Disabled: `#64748B` (Muted gray)
- **Color Usage Rules**:
  - **Deep Blue** = Structure, navigation, primary actions
  - **Bright Blue** = Interactivity, connectivity, live data
  - **Elegant Green** = Healthy status, online devices, optimal performance
  - **Elegant Purple** = AI features, optimization, intelligence
  - **Gray** = Inactive, pending, unknown status
  - **Soft Amber** = Warning, degraded service, attention needed
  - **Controlled Red** = Critical alerts, offline devices, failures
- **Device Status Colors** (Map markers and badges):
  - Online: Success green (`#059669`)
  - Offline: Error red (`#DC2626`)
  - Degraded: Warning amber (`#F59E0B`)
  - Suspended: Neutral gray (`#64748B`)
  - Rebooting: Secondary blue (`#0EA5E9`)
- **Toggle Location**: Theme toggle button ONLY in `PageHeader` (removed from Sidebar and MobileNavbar to avoid duplicates)
- **Theme Connection**: `ThemeProvider` connected to `MaterialApp.router` via `context.watch<ThemeProvider>()` in `main.dart`
- **Storage**: Theme preference saved via `SharedPreferences` under key `__theme_mode__`
- **Font**: Uses `google_fonts: ^6.2.1` with Inter font (clean, professional, enterprise)
- **Design Elements**: 
  - Rounded borders (8-12px)
  - Elevation/shadows for depth: `BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4))`
  - Bold text for emphasis
  - Zebra striping in tables
  - Status badges with icons
  - Live status indicators (pulse animation for real-time data)

### AI Chatbot Integration (Simulated)
- **Header Button**: Icon button in PageHeader that simulates AI assistant capability
- **Icon**: `Icons.psychology_outlined` or `Icons.smart_toy_outlined` (AI assistance icon)
- **Behavior**: Opens a dialog/bottom sheet with informational message
- **Message Content**: "Este sistema puede integrar un asistente de IA para optimizar redes en tiempo real, predecir fallos, recomendar políticas de QoS, analizar patrones de consumo y automatizar decisiones de infraestructura basadas en machine learning."
- **Purpose**: Demonstrate potential AI integration for network intelligence without actual implementation
- **Visual**: Subtle pulse animation on icon to draw attention

### Data Layer (Mock/Hardcoded)
- **Mock Data**: All data in [lib/data/mock_data.dart](lib/data/mock_data.dart)
  - **Devices (CPE)**: 120 devices distributed across 6 locations
    - **Distribution**:
      - 2 large locations: 30-35 CPE each (Ciudad de México, Madrid)
      - 2 medium locations: 20-25 CPE each (Monterrey, Miami)
      - 2 small locations: 10-15 CPE each (Bogotá, Los Ángeles)
    - **Status Distribution**:
      - 85% Online (healthy, normal operation)
      - 8% Degraded (high latency, packet loss)
      - 5% Offline (connection lost, critical)
      - 2% Suspended (administrative)
    - **Device Types**: Modems, routers, gateways (residential and enterprise)
    - **Attributes**: Serial, MAC, Model, Firmware, IP, Uptime, Signal strength
  - **Subscribers**: 100-110 subscribers (some with multiple devices)
    - Service plans with bandwidth limits
    - Subscriber-device relationships
    - Account status (Active, Suspended, Limited)
  - **Locations**: 6 international locations with geolocation
    - Ciudad de México, México (19.4326, -99.1332)
    - Monterrey, México (25.6866, -100.3161)
    - Madrid, España (40.4168, -3.7038)
    - Miami, USA (25.7617, -80.1918)
    - Bogotá, Colombia (4.7110, -74.0721)
    - Los Ángeles, USA (34.0522, -118.2437)
  - **Alerts**: Network incidents and events
    - High latency warnings
    - Device offline alerts
    - Bandwidth threshold exceeded
    - Firmware update available
    - Security events
  - **QoS Profiles**: Bandwidth policies and service tiers
    - Residential: 50 Mbps, 100 Mbps, 200 Mbps
    - Business: 500 Mbps, 1 Gbps, 10 Gbps
    - Priority levels (Low, Medium, High, Critical)
  - **Metrics**: Simulated real-time data
    - Latency (ms)
    - Throughput (Mbps)
    - Packet loss (%)
    - Uptime (%)
    - Last heartbeat
  - **Exercise Info**: Fiscal year 2026 (January-December)
- **Date Formats**: Spanish locale ("3 de enero del 2026")
- **Temporal Persistence**: Users can modify device status, QoS, subscriber assignments during session
- **No Real Persistence**: All changes lost on page refresh/app restart
- **No Backend**: Zero API calls, zero database queries, pure in-memory operations
- **Reactive Updates**: Status changes (Suspend, Reboot, Limit BW) instantly update Map markers, KPIs, and Analytics
- **Models**: Network-specific models in [lib/models/](lib/models/)

### Data Models

```dart
// Device (CPE - Customer Premises Equipment)
class Device {
  final String id;
  final String serial;
  final String mac;
  final String model; // 'Modem', 'Router', 'Gateway'
  final String type; // 'residential' | 'business'
  final String firmware;
  final String locationId;
  final String? subscriberId; // Puede no estar asignado
  final String status; // 'online' | 'offline' | 'degraded' | 'suspended' | 'rebooting'
  final double latitude;
  final double longitude;
  final String? ipAddress;
  final DateTime? lastHeartbeat;
  final int uptimeSeconds; // Uptime en segundos
  final double signalStrength; // -100 to 0 dBm
  final double latency; // ms
  final double downloadSpeed; // Mbps
  final double uploadSpeed; // Mbps
  final double packetLoss; // %
  final int bandwidthLimit; // Mbps (0 = unlimited)
  final String? qosProfileId;
  final DateTime? lastReboot;
  final String? notes;
}

// Subscriber (User/Client)
class Subscriber {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String accountStatus; // 'active' | 'suspended' | 'limited'
  final String servicePlan; // 'Residential 50Mbps', 'Business 1Gbps', etc.
  final int bandwidthLimit; // Mbps
  final List<String> deviceIds; // Devices asignados a este subscriber
  final DateTime createdAt;
  final String? billingAddress;
  final String? notes;
}

// Location (Physical Site)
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
}

// Alert (Network Event/Incident)
class Alert {
  final String id;
  final String deviceId;
  final String type; // 'offline' | 'high_latency' | 'bandwidth_exceeded' | 'firmware_update' | 'security'
  final String severity; // 'info' | 'warning' | 'critical'
  final String message;
  final DateTime timestamp;
  final bool resolved;
  final DateTime? resolvedAt;
  final String? resolvedBy;
  final String? notes;
}

// QoSProfile (Quality of Service Profile)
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
}

// NetworkMetrics (Aggregated Metrics)
class NetworkMetrics {
  final int totalDevices;
  final int onlineDevices;
  final int offlineDevices;
  final int degradedDevices;
  final double averageLatency;
  final double averageThroughput;
  final double networkHealthScore; // 0-100%
  final int activeAlerts;
  final int criticalAlerts;
  final DateTime timestamp;
}

// AuditLog (Simulated Activity Tracking)
class AuditLog {
  final String id;
  final String action; // 'device_suspended', 'qos_changed', 'device_rebooted', etc.
  final String? deviceId;
  final String? subscriberId;
  final String performedBy; // 'Admin', 'System', etc.
  final DateTime timestamp;
  final Map<String, dynamic>? details;
}
```

### Sample Location Data
```
Ubicaciones (6):
1. Ciudad de México, México
   - Lat: 19.4326, Lon: -99.1332
   - 30-35 CPE (location grande)
   - Timezone: America/Mexico_City
   
2. Monterrey, México
   - Lat: 25.6866, Lon: -100.3161
   - 20-25 CPE (location mediana)
   - Timezone: America/Monterrey
   
3. Madrid, España
   - Lat: 40.4168, Lon: -3.7038
   - 30-35 CPE (location grande)
   - Timezone: Europe/Madrid
   
4. Miami, USA
   - Lat: 25.7617, Lon: -80.1918
   - 20-25 CPE (location mediana)
   - Timezone: America/New_York
   
5. Bogotá, Colombia
   - Lat: 4.7110, Lon: -74.0721
   - 10-15 CPE (location pequeña)
   - Timezone: America/Bogota
   
6. Los Ángeles, USA
   - Lat: 34.0522, Lon: -118.2437
   - 10-15 CPE (location pequeña)
   - Timezone: America/Los_Angeles

Device Models:
- Residential: 'Modem Fibra 200M', 'Router Wifi 6', 'Gateway Doble Banda'
- Business: 'Router Empresarial 1G', 'Gateway 10G', 'Firewall Router'

Service Plans:
- Residential: 50 Mbps, 100 Mbps, 200 Mbps, 500 Mbps
- Business: 500 Mbps, 1 Gbps, 2.5 Gbps, 10 Gbps
```

## Project Structure

```
lib/
├── main.dart                    # App entry, MultiProvider setup
├── data/                        # Mock/hardcoded data
│   └── mock_data.dart           # Central data hub (120 devices, 6 locations, subscribers, alerts, QoS)
├── functions/                   # Pure utility functions
│   ├── date_format.dart         # "3 de enero del 2026" formatting
│   ├── date_time_format.dart    # Full date/time formatting
│   ├── month_name.dart          # Month names in Spanish
│   ├── latency_format.dart      # "45 ms" formatting
│   ├── bandwidth_format.dart    # "150 Mbps" formatting
│   └── ...other utilities
├── helpers/                     # Shared utilities and constants
│   ├── constants.dart           # Breakpoints (mobileSize = 768), routes, map config
│   ├── globals.dart             # Global keys (navigation, snackbar)
│   └── ...other helpers
├── internationalization/        # i18n with intl package (Spanish)
├── models/                      # Dart models
│   ├── device.dart
│   ├── subscriber.dart
│   ├── location.dart
│   ├── alert.dart
│   ├── qos_profile.dart
│   ├── network_metrics.dart
│   ├── audit_log.dart
│   └── models.dart              # Barrel file
├── pages/                       # Full-page widgets
│   ├── main_container/          # Main layout with sidebar/navbar + header
│   │   └── main_container_page.dart
│   ├── network_map/             # Network Map (landing page)
│   │   ├── network_map_page.dart
│   │   └── widgets/
│   │       ├── device_marker.dart
│   │       ├── map_overlay.dart
│   │       ├── device_detail_panel.dart
│   │       └── location_cluster.dart
│   ├── devices/                 # Device Management (CRUD)
│   │   ├── devices_page.dart
│   │   └── widgets/
│   │       ├── device_form.dart
│   │       ├── device_pluto_grid.dart
│   │       ├── device_mobile_card.dart
│   │       └── device_actions_menu.dart
│   ├── subscribers/             # Subscriber Management
│   │   ├── subscribers_page.dart
│   │   └── widgets/
│   │       ├── subscriber_form.dart
│   │       ├── subscriber_device_list.dart
│   │       └── subscriber_card.dart
│   ├── monitoring/              # Real-time Monitoring
│   │   ├── monitoring_page.dart
│   │   └── widgets/
│   │       ├── latency_chart.dart
│   │       ├── throughput_chart.dart
│   │       ├── device_status_widget.dart
│   │       └── live_metrics_panel.dart
│   ├── qos/                     # QoS & Bandwidth Management
│   │   ├── qos_page.dart
│   │   └── widgets/
│   │       ├── qos_profile_card.dart
│   │       ├── bandwidth_control.dart
│   │       └── traffic_shaping_widget.dart
│   ├── alerts/                  # Alerts & Incidents
│   │   ├── alerts_page.dart
│   │   └── widgets/
│   │       ├── alert_card.dart
│   │       ├── alert_filter.dart
│   │       └── alert_timeline.dart
│   ├── analytics/               # Network Analytics
│   │   ├── analytics_page.dart
│   │   └── widgets/
│   │       ├── consumption_chart.dart
│   │       ├── health_score_widget.dart
│   │       ├── performance_trends.dart
│   │       └── location_comparison.dart
│   ├── audit/                   # Audit Log
│   │   ├── audit_page.dart
│   │   └── widgets/
│   │       └── audit_log_table.dart
│   ├── settings/                # Settings
│   │   ├── settings_page.dart
│   │   └── widgets/
│   └── page_not_found/          # 404 fallback
│       └── page_not_found.dart
├── providers/                   # ChangeNotifier providers
│   ├── navigation_provider.dart
│   ├── theme_provider.dart
│   ├── device_provider.dart
│   ├── subscriber_provider.dart
│   ├── location_provider.dart
│   ├── alert_provider.dart
│   ├── qos_profile_provider.dart
│   └── analytics_provider.dart
├── router/                      # GoRouter configuration
│   └── router.dart
├── theme/                       # Theme definitions
│   └── theme.dart               # AppTheme with light/dark modes
└── widgets/                     # Global reusable UI components
    ├── sidebar/
    │   ├── sidebar.dart
    │   └── sidebar_item.dart
    ├── navbar/
    │   └── mobile_navbar.dart
    ├── header/
    │   └── page_header.dart
    ├── chatbot/
    │   └── ai_assistant_dialog.dart
    ├── maps/
    │   ├── custom_map_marker.dart
    │   ├── map_controls.dart
    │   └── heatmap_layer.dart
    ├── kpi_card.dart
    ├── status_badge.dart
    └── charts/
        ├── line_chart_widget.dart
        ├── pie_chart_widget.dart
        ├── bar_chart_widget.dart
        ├── donut_chart_widget.dart
        └── area_chart_widget.dart
```

## Critical Dependencies & Integration Points

### UI Libraries
- **flutter_map: ^7.0.2**: Interactive maps with OpenStreetMap tiles (Leaflet-style for Flutter)
- **latlong2: ^0.9.0**: Latitude/longitude handling for map markers
- **pluto_grid: ^8.0.0**: Data tables for desktop with `PlutoPagination` (20 rows per page)
- **syncfusion_flutter_charts: ^latest**: Professional charts for analytics (line, pie, bar, donut, area)
- **google_fonts: ^6.2.1**: Typography via Inter font (clean, professional)
- **provider: ^6.1.1**: State management
- **go_router: ^14.8.1**: Navigation and routing
- **shared_preferences: ^2.2.2**: Theme mode persistence only
- **url_launcher: ^6.2.0**: For opening https://cbluna.com/ in same window

### Demo-Specific
- **No external services**: All third-party services removed
- **No authentication**: Direct access to all pages
- **Temporal persistence**: CRUD operations work in-memory during session
- **Responsive Design**:
  - Desktop (>768px): Full map view, PlutoGrid tables, collapsible sidebar
  - Mobile (≤768px): Compact map, Card layouts, hamburger navbar
- **PlutoGrid Configuration**:
  - Use `PlutoPagination` (NOT `PlutoLazyPagination`) with `pageSize: 20` for hardcoded data
  - Provider builds ALL rows at once - PlutoPagination handles pagination automatically
  - Pass `rows: deviceProvider.deviceRows` directly to PlutoGrid
  - Add `ValueKey` with `themeMode` to force rebuild on theme change
- **Date Format**: Spanish locale
  - **Full DateTime**: "3 de enero del 2026 a las 13:30"
  - **Date only**: "3 de enero del 2026"
- **Network Format**: 
  - Latency: `45 ms`
  - Bandwidth: `150 Mbps` / `1.2 Gbps`
  - Signal: `-65 dBm`
  - Uptime: `99.8%`
- **Exit Button**: "Salir de la Demo" - Redirects to https://cbluna.com/ in same window

## Important Conventions

### Naming & Organization
- **Files**: `snake_case.dart` for files, PascalCase for classes, camelCase for variables
- **Imports**: Group as (1) dart:, (2) package:flutter, (3) package:third_party, (4) relative imports
- **Constants**: SCREAMING_SNAKE_CASE for constants

### State Updates
- **Never mutate**: Always create new instances or use `notifyListeners()` in ChangeNotifiers
- **Build context usage**: Pass context when needed for theme/localization, avoid storing globally
- **Disposal**: Remember to dispose listeners/controllers in `dispose()` methods

### Error Handling
- **No network errors**: No API calls to fail
- **UI feedback**: Use SnackBar for user messages
- **Validation**: Client-side only (email format, required fields, numeric validation)

## Build & Deployment

### Commands
```bash
# Clean & prepare
flutter clean && flutter pub get

# Web deployment
flutter build web --release
# Output: build/web/

```

## Pages Overview - UYFI Network Platform

### Core Philosophy
**The Network Map is PRIMARY.** Every action should reflect back to the map. When a user suspends a device, the map marker changes instantly. When bandwidth is limited, the map shows the throttle.

This isn't just a dashboard with a map tab. The map IS the dashboard.

---

### Page Structure (9 pages)

All pages except Network Map include KPI cards at the top showing:
- **Total Devices** (all CPE count)
- **Online Devices** (healthy status)
- **Offline Devices** (critical status)
- **Network Health Score** (0-100%, calculated from avg latency, uptime, packet loss)

---

### 1. Network Map (`/`) — **LANDING PAGE**
**Purpose**: Geographic visualization of network infrastructure

**Layout**:
- **Full-screen map** (flutter_map + OpenStreetMap)
- **Floating KPI Panel** (top-right corner):
  - Total Devices
  - Online / Offline / Degraded
  - Active Alerts
  - Network Health Score
- **Device Markers**:
  - Color-coded by status (green=online, red=offline, amber=degraded, gray=suspended, blue=rebooting)
  - Icon varies by device type (modem/router/gateway)
  - Pulse animation for online devices
  - Click marker → opens **Sliding Device Detail Panel** (right side)

**Device Detail Panel** (Slide-in from right):
```
┌─ Serial: CPE-MEX-001234
├─ MAC: 00:1A:2B:3C:4D:5E
├─ Model: Router Wifi 6
├─ Firmware: v2.4.1
├─ Location: Ciudad de México
├─ Subscriber: Juan Pérez (jperez@example.com)
├─ Status Badge: [Online] with green background
├─ IP: 192.168.1.45
├─ Last Heartbeat: 2 minutos atrás
├─ Uptime: 99.8% (23d 14h 32m)
├─ Signal: -58 dBm (Excelente)
├─ Latency: 12 ms
├─ Download: 195 Mbps / 200 Mbps limit
├─ Upload: 48 Mbps / 50 Mbps limit
├─ Packet Loss: 0.02%
├─ QoS Profile: Residential Standard
├─ Last Reboot: 23 días atrás
└─ Action Buttons:
   • Reboot (simulated)
   • Suspend (simulated)
   • Limit Bandwidth (opens modal)
   • View Metrics History
```

**Map Controls**:
- Zoom in/out
- Center on location (dropdown selector)
- Filter by status (checkboxes: Online, Offline, Degraded, Suspended)
- Toggle heatmap (bandwidth consumption)

**Interactions**:
- Click marker → View detail panel
- Reboot → Status changes to "Rebooting" for 30s (simulated), then back to "Online"
- Suspend → Marker turns gray, status "Suspended"
- Limit BW → Opens modal to set temporary limit (updates marker label)

---

### 2. Device Management (`/devices`)
**Purpose**: CRUD operations for CPE devices

**Desktop Layout**:
- **Top Section**: KPIs + "Add Device" button
- **Main Section**: PlutoGrid table with columns:
  - Serial
  - MAC
  - Model
  - Type (Residential/Business)
  - Firmware
  - Location
  - Subscriber
  - Status (badge with icon)
  - Latency
  - Uptime %
  - Acciones (View/Edit/Delete)

**Mobile Layout**:
- KPIs
- Searchbar
- Filter chips (Status, Location, Type)
- Cards with device info (not table)

**Features**:
- Add new device (form modal)
- Edit device (form modal)
- Delete device (confirmation)
- Bulk actions (Reboot All, Suspend Selected)
- Export to CSV (simulated)

---

### 3. Subscriber Management (`/subscribers`)
**Purpose**: Manage subscribers and their device assignments

**Components**:
- **KPIs**: Total Subscribers, Active, Suspended, Total Bandwidth Allocated
- **Table/Cards**:
  - Subscriber Name
  - Email
  - Service Plan
  - Device Count
  - Bandwidth Limit
  - Account Status (badge)
  - Actions (View/Edit/Assign Device)

**Subscriber Detail Modal**:
- Personal info
- Service plan details
- List of assigned devices (with quick actions)
- Billing address
- Notes

---

### 4. Real-time Monitoring (`/monitoring`)
**Purpose**: Live metrics and performance tracking

**Layout**:
- **KPIs**: Avg Latency, Avg Throughput, Packet Loss %, Active Devices
- **Charts** (Syncfusion):
  - Line chart: Latency over time (last 24h)
  - Line chart: Throughput over time (last 24h)
  - Bar chart: Top 10 devices by bandwidth consumption
  - Donut chart: Devices by status

**Live Metrics Panel** (updates every 5s - simulated):
- Current network load
- Peak usage time
- Slowest devices (latency)
- Highest consumers (bandwidth)

---

### 5. QoS & Bandwidth Management (`/qos`)
**Purpose**: Bandwidth policies and traffic shaping

**Components**:
- **KPIs**: Total Profiles, Devices with QoS, Avg BW Usage
- **QoS Profiles Section** (cards):
  - Profile name (e.g., "Residential Standard")
  - Tier (Residential/Business)
  - Download/Upload limits
  - Priority level
  - Devices using this profile
  - Actions (Edit/Delete/Assign to Devices)

**Traffic Shaping Widget**:
- Enable/disable traffic shaping (toggle)
- Set global bandwidth limits
- Prioritize critical devices

---

### 6. Alerts & Incidents (`/alerts`)
**Purpose**: Network event tracking

**Components**:
- **KPIs**: Total Alerts, Critical, Warnings, Resolved Today
- **Alert Cards/Table**:
  - Severity indicator (icon + color)
  - Alert type (Offline, High Latency, BW Exceeded, Firmware Update, Security)
  - Device serial
  - Location
  - Message
  - Timestamp
  - Status (Active/Resolved)
  - Actions (View Details/Resolve/Add Note)

**Alert Timeline**:
- Visual timeline of alerts over last 7 days

---

### 7. Network Analytics (`/analytics`)
**Purpose**: Historical data and trends

**Components**:
- **KPIs**: Avg Health Score, Total Uptime %, Data Transferred (TB), Peak Consumption
- **Charts** (Syncfusion):
  - Area chart: Network consumption over time
  - Line chart: Health score trend
  - Bar chart: Consumption by location
  - Comparison chart: Performance by device type

**Filters**:
- Date range picker
- Location multiselect
- Device type filter

---

### 8. Audit Log (`/audit`)
**Purpose**: Activity tracking (simplified)

**Components**:
- **Table/Cards**:
  - Action (e.g., "Device Suspended", "QoS Changed")
  - Device/Subscriber affected
  - Performed by (Admin/System)
  - Timestamp
  - Details (expandable)

---

### 9. Settings (`/settings`)
**Purpose**: System configuration

**Sections**:
- **Network Settings**:
  - Default QoS profiles
  - Alert thresholds (latency, packet loss, uptime)
  - Map refresh interval
- **Display Settings**:
  - Theme (handled via header button)
  - Map tile provider (OpenStreetMap, Satellite)
  - KPI visibility
- **Integration Placeholder**:
  - API endpoints (locked)
  - Webhook configuration (locked)

---

## PlutoGrid Design Standards

### ⚠️ PATRÓN CRÍTICO - PlutoGrid con Datos Hardcodeados

**NUNCA usar `PlutoLazyPagination` en demos con datos mock/hardcodeados.**

Este es el patrón probado y funcional usado en proyectos reales (solo que con Supabase en lugar de MockData):

#### 1. Provider construye TODAS las rows

```dart
class DeviceProvider extends ChangeNotifier {
  List<Device> _devices = [];
  List<PlutoRow> deviceRows = []; // ← Lista de rows para PlutoGrid
  
  void _buildDeviceRows() {
    deviceRows.clear();
    
    for (Device device in _devices) {
      deviceRows.add(PlutoRow(cells: {
        'id': PlutoCell(value: device.id),
        'serial': PlutoCell(value: device.serial),
        'mac': PlutoCell(value: device.mac),
        'model': PlutoCell(value: device.model),
        'status': PlutoCell(value: device.status),
        'location': PlutoCell(value: device.locationId),
        'subscriber': PlutoCell(value: device.subscriberId ?? 'Sin asignar'),
        'latency': PlutoCell(value: device.latency),
        'uptime': PlutoCell(value: device.uptimeSeconds),
        // ... otros campos
        '_objeto': PlutoCell(value: device), // ← Objeto completo oculto
      }));
    }
  }
  
  // Llamar _buildDeviceRows() después de CRUD:
  Future<void> initialize() async {
    _devices = List.from(MockData.devices);
    _buildDeviceRows(); // ← Construir rows después de cargar
    notifyListeners();
  }
  
  Future<void> addDevice(Device device) async {
    _devices.add(device);
    _buildDeviceRows(); // ← Reconstruir rows
    notifyListeners();
  }
  
  Future<void> updateDevice(String id, Device device) async {
    final index = _devices.indexWhere((d) => d.id == id);
    _devices[index] = device;
    _buildDeviceRows(); // ← Reconstruir rows
    notifyListeners();
  }
  
  Future<void> suspendDevice(String id) async {
    final index = _devices.indexWhere((d) => d.id == id);
    _devices[index] = _devices[index].copyWith(status: 'suspended');
    _buildDeviceRows(); // ← Reconstruir rows
    notifyListeners();
  }
}
```

#### 2. PlutoGrid usa rows del provider + PlutoPagination simple

```dart
class DevicePlutoGrid extends StatefulWidget {
  @override
  Widget build(BuildContext context) {
    final deviceProvider = context.watch<DeviceProvider>(); // ← watch para reactividad
    
    return PlutoGrid(
      columns: _buildColumns(theme, deviceProvider),
      rows: deviceProvider.deviceRows, // ← Rows del provider
      onLoaded: (event) {
        stateManager = event.stateManager;
      },
      configuration: PlutoGridConfiguration(...),
      createFooter: (stateManager) {
        stateManager.setPageSize(20, notify: false); // ← Registros por página
        return PlutoPagination(stateManager); // ← Paginación simple
      },
    );
  }
}
```

#### 3. Resultado

- **120 devices** con `pageSize: 20` → **6 páginas** (20, 20, 20, 20, 20, 20)
- PlutoPagination divide automáticamente las rows
- Totalmente reactivo: cualquier CRUD actualiza la tabla automáticamente
- **NO usar `PlutoLazyPagination`** con datos mock - solo complica innecesariamente

### Container & Borders
```dart
Container(
  decoration: BoxDecoration(
    color: theme.surface,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: theme.border, width: 1),
    boxShadow: [
      BoxShadow(
        color: theme.textPrimary.withOpacity(0.05),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: PlutoGrid(...),
  ),
)
```

### Column Auto-Sizing
```dart
configuration: PlutoGridConfiguration(
  columnSize: const PlutoGridColumnSizeConfig(
    autoSizeMode: PlutoAutoSizeMode.scale,
    resizeMode: PlutoResizeMode.normal,
  ),
)
```

### Status Badge Renderer (Device Status)
```dart
renderer: (ctx) {
  final status = ctx.cell.value as String;
  Color badgeColor;
  IconData icon;
  
  switch (status.toLowerCase()) {
    case 'online':
      badgeColor = theme.success;
      icon = Icons.check_circle;
      break;
    case 'offline':
      badgeColor = theme.error;
      icon = Icons.cancel;
      break;
    case 'degraded':
      badgeColor = theme.warning;
      icon = Icons.warning;
      break;
    case 'suspended':
      badgeColor = theme.neutral;
      icon = Icons.block;
      break;
    case 'rebooting':
      badgeColor = theme.secondary;
      icon = Icons.refresh;
      break;
    default:
      badgeColor = theme.neutral;
      icon = Icons.help_outline;
  }
  
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: badgeColor.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: badgeColor, width: 1),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: badgeColor),
        const SizedBox(width: 6),
        Text(
          status.toUpperCase(),
          style: TextStyle(
            color: badgeColor,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}
```

### Device Type Icon Renderer
```dart
renderer: (ctx) {
  final model = ctx.cell.value as String;
  IconData icon;
  
  if (model.toLowerCase().contains('modem')) {
    icon = Icons.router;
  } else if (model.toLowerCase().contains('router')) {
    icon = Icons.settings_input_antenna;
  } else if (model.toLowerCase().contains('gateway')) {
    icon = Icons.hub;
  } else {
    icon = Icons.devices;
  }
  
  return Center(
    child: Icon(icon, size: 20, color: theme.primary),
  );
}
```

### Latency Renderer
```dart
renderer: (ctx) {
  final latency = ctx.cell.value as double;
  Color textColor;
  
  if (latency < 20) {
    textColor = theme.success;
  } else if (latency < 50) {
    textColor = theme.warning;
  } else {
    textColor = theme.error;
  }
  
  return Text(
    '${latency.toStringAsFixed(0)} ms',
    style: TextStyle(
      color: textColor,
      fontWeight: FontWeight.w600,
    ),
  );
}
```

## Quick Links
- **Demo Purpose**: Showcase CBLuna's capabilities in creating sophisticated network infrastructure management platforms for ISPs and enterprises requiring multi-location connectivity control.
- **Business Context**: A global ISP/carrier managing **120 CPE devices** distributed across **6 international locations** (Ciudad de México, Monterrey, Madrid, Miami, Bogotá, Los Ángeles), serving subscribers with real-time monitoring, QoS orchestration, and network optimization during fiscal year 2026.
- **Design System**: Institutional blue/cyan/purple palette with enterprise network platform aesthetic (Stripe + Datadog + Cisco style)
- **Key Features**: Interactive network map, device management, real-time monitoring, QoS orchestration, subscriber control, network analytics, alert management
- **Target Audience**: ISP Directors, NOC Managers, Network Operations teams, C-Level executives evaluating network management solutions
- **Main Site**: https://cbluna.com/ (exit button destination)

---

