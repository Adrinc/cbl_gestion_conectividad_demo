# 📋 Plan de Acción - UYFI Network Intelligence

## 🎯 Metodología
**Construcción incremental y funcional**: Cada fase termina con funcionalidad visible y probada. No pasamos a la siguiente hasta validar la anterior.

---

## 📦 **FASE 0: Fundación y Limpieza**
### 🎯 Objetivo: Base limpia y dependencias correctas

**Pasos:**
1. **Limpiar proyecto base** (eliminar código HR anterior)
   - Borrar mock_data.dart de RRHH
   - Borrar todos los providers de empleados/asistencia/evaluaciones
   - Borrar todos los modelos de RRHH
   - Borrar todas las páginas de RRHH (dashboard, empleados, asistencia, etc.)
   - Mantener solo estructura base (theme, navigation, router básico)

2. **Actualizar pubspec.yaml**
   - Agregar `flutter_map: ^7.0.2`
   - Agregar `latlong2: ^0.9.0`
   - Validar `pluto_grid: ^8.0.0`
   - Validar `syncfusion_flutter_charts`
   - Validar `provider`, `go_router`, `google_fonts`, `shared_preferences`, `url_launcher`

3. **Ejecutar `flutter pub get`**

4. **Validar que compile** (`flutter run -d chrome`)

---

## 🏗️ **FASE 1: Tema y Sistema de Diseño**
### 🎯 Objetivo: Estética enterprise network platform funcional

**Pasos:**
1. **Actualizar theme.dart**
   - Implementar paleta institucional azul/cyan/purple
   - Light mode completo
   - Dark mode completo
   - Status colors (Online/Offline/Degraded/Suspended/Rebooting)

2. **Actualizar ThemeProvider**
   - Mantener lógica de persistencia con SharedPreferences

3. **Probar toggle de tema** (light/dark debe funcionar)

---

## 📐 **FASE 2: Modelos de Datos**
### 🎯 Objetivo: Estructura de datos de red completa

**Pasos:**
1. **Crear modelos en `lib/models/`**
   - `device.dart` (CPE con todas sus propiedades)
   - `subscriber.dart` (clientes con service plans)
   - `location.dart` (6 ubicaciones internacionales)
   - `alert.dart` (eventos de red)
   - `qos_profile.dart` (políticas de ancho de banda)
   - `network_metrics.dart` (métricas agregadas)
   - `audit_log.dart` (tracking básico)
   - `models.dart` (barrel file)

2. **Agregar métodos útiles**
   - `copyWith()` en Device para cambios de estado
   - `toJson()` / `fromJson()` básicos (opcional)

3. **Validar que compile**

---

## 🗄️ **FASE 3: Mock Data (Hardcoded)**
### 🎯 Objetivo: 120 CPE distribuidos en 6 ubicaciones con datos realistas

**Pasos:**
1. **Crear `lib/data/mock_data.dart`**

2. **Generar 6 ubicaciones**
   - Ciudad de México (30-35 CPE)
   - Monterrey (20-25 CPE)
   - Madrid (30-35 CPE)
   - Miami (20-25 CPE)
   - Bogotá (10-15 CPE)
   - Los Ángeles (10-15 CPE)

3. **Generar 120 devices**
   - 85% Online (latencia baja, buen uptime)
   - 8% Degraded (latencia alta, packet loss)
   - 5% Offline (sin heartbeat)
   - 2% Suspended (administrativo)
   - Mix de Modems, Routers, Gateways
   - Mix de Residential y Business
   - Coordenadas geográficas realistas por location
   - Seriales únicos (CPE-MEX-001, CPE-MAD-045, etc.)
   - MACs válidas
   - IPs privadas simuladas
   - Firmware versions variadas
   - Métricas realistas (latency, speed, signal, uptime)

4. **Generar 100-110 subscribers**
   - Nombres ficticios
   - Emails válidos
   - Service plans variados (50Mbps, 100Mbps, 1Gbps, etc.)
   - Algunos con múltiples devices
   - Account status variados

5. **Generar QoS Profiles**
   - Residential: 50M, 100M, 200M, 500M
   - Business: 500M, 1G, 2.5G, 10G
   - Priority levels

6. **Generar Alerts (20-30)**
   - Device offline alerts
   - High latency warnings
   - Bandwidth exceeded
   - Firmware updates available
   - Security events

7. **Generar Audit Logs básicos (últimas actividades)**

8. **Validar estructura** (printar en consola para verificar)

---

## 🔌 **FASE 4: Providers de Estado**
### 🎯 Objetivo: Lógica de negocio reactiva

**Pasos:**
1. **Mantener/actualizar providers base**
   - `NavigationProvider` (ya existe)
   - `ThemeProvider` (ya existe)

2. **Crear `DeviceProvider`**
   - Cargar devices desde MockData
   - Construir `deviceRows` para PlutoGrid
   - Métodos: addDevice, updateDevice, deleteDevice, suspendDevice, rebootDevice, limitBandwidth
   - Método `_buildDeviceRows()` que se llama después de cada cambio
   - `notifyListeners()` para reactividad

3. **Crear `SubscriberProvider`**
   - Cargar subscribers desde MockData
   - CRUD básico
   - Asignar/desasignar devices

4. **Crear `LocationProvider`**
   - Cargar locations desde MockData
   - Calcular estadísticas por ubicación (online/offline counts)

5. **Crear `AlertProvider`**
   - Cargar alerts desde MockData
   - Resolver/descartar alerts
   - Crear nuevas alerts (simulated)

6. **Crear `QoSProfileProvider`**
   - Cargar profiles desde MockData
   - Asignar profiles a devices

7. **Crear `AnalyticsProvider`**
   - Calcular Network Health Score
   - Calcular métricas agregadas (avg latency, throughput, uptime)
   - Generar datos para charts

8. **Registrar providers en `main.dart`**
   - MultiProvider con todos los providers
   - Inicializar providers al arrancar app

9. **Validar reactividad** (cambiar estado de device debe actualizar UI)

---

## 🧭 **FASE 5: Routing y Navegación**
### 🎯 Objetivo: Sistema de rutas completo

**Pasos:**
1. **Actualizar `lib/router/router.dart`**
   - Definir 9 rutas:
     - `/` → Network Map (landing)
     - `/devices` → Device Management
     - `/subscribers` → Subscriber Management
     - `/monitoring` → Real-time Monitoring
     - `/qos` → QoS & Bandwidth
     - `/alerts` → Alerts & Incidents
     - `/analytics` → Network Analytics
     - `/audit` → Audit Log
     - `/settings` → Settings
   - Redirect 404 a `/`
   - Sin animaciones de transición

2. **Crear páginas placeholder** (temporales)
   - Cada página con Scaffold + AppBar + texto simple
   - Solo para validar navegación

3. **Probar navegación** (que cambie de ruta correctamente)

---

## 🎨 **FASE 6: Layout Principal y Componentes Globales**
### 🎯 Objetivo: Sidebar, Header, Navbar funcionales

**Pasos:**
1. **Crear `MainContainerPage`**
   - Responsive layout (Sidebar en desktop, Navbar en mobile)
   - Breakpoint 768px

2. **Crear Sidebar (desktop)**
   - Logo UYFI
   - Items de navegación con íconos
   - Highlight de ruta activa
   - Botón "Salir" (redirect a cbluna.com)
   - Collapsible opcional

3. **Crear Mobile Navbar (hamburger drawer)**
   - Mismo contenido que Sidebar
   - Cierra automáticamente al navegar

4. **Crear PageHeader**
   - Título de página dinámico
   - Breadcrumbs opcional
   - Botón AI Chatbot (abre dialog informativo)
   - Theme toggle button

5. **Crear AI Dialog**
   - Mensaje: "Este sistema puede integrar un asistente de IA para optimizar redes en tiempo real, predecir fallos, recomendar políticas de QoS, analizar patrones de consumo y automatizar decisiones de infraestructura basadas en machine learning."
   - Botón cerrar

6. **Crear KPI Card widget reutilizable**
   - Título
   - Valor
   - Ícono
   - Color
   - Trend opcional (arrow up/down)

7. **Crear Status Badge widget**
   - Online/Offline/Degraded/Suspended/Rebooting
   - Con íconos y colores correctos

8. **Probar responsive** (desktop y mobile deben verse bien)

---

## 🗺️ **FASE 7: Network Map (Página Principal) - CRÍTICA**
### 🎯 Objetivo: Mapa interactivo protagonista funcional

**Pasos:**
1. **Crear `NetworkMapPage`**
   - Layout full-screen con mapa
   - Floating KPI panel (top-right)

2. **Implementar flutter_map básico**
   - OpenStreetMap tiles
   - Zoom inicial en Ciudad de México
   - Controles de zoom

3. **Agregar Device Markers**
   - 120 markers en mapa (uno por device)
   - Color según status (green/red/amber/gray/blue)
   - Ícono según tipo (modem/router/gateway)
   - Pulse animation en markers online

4. **Implementar Map Controls**
   - Dropdown "Center on location"
   - Checkboxes de filtro por status
   - Toggle heatmap (bandwidth consumption) - placeholder

5. **KPI Panel flotante**
   - Total Devices
   - Online / Offline / Degraded
   - Active Alerts
   - Network Health Score

6. **Crear Device Detail Panel (sliding)**
   - Panel lateral derecho
   - Se abre al hacer click en marker
   - Muestra info completa del device
   - Action buttons: Reboot, Suspend, Limit BW, Ver Métricas

7. **Implementar acciones simuladas**
   - Reboot → Status "Rebooting" por 30s, luego "Online"
   - Suspend → Status "Suspended", marker gris
   - Limit BW → Modal para ingresar límite temporal

8. **Validar reactividad**
   - Cambio de status debe actualizar marker inmediatamente
   - KPIs deben reflejar cambios

9. **Probar interactividad completa**

---

## 📊 **FASE 8: Device Management Page**
### 🎯 Objetivo: CRUD de dispositivos funcional

**Pasos:**
1. **Crear `DevicesPage`**
   - KPIs top (Total, Online, Offline, Health Score)
   - Botón "Add Device"

2. **Desktop: PlutoGrid con 120 devices**
   - Columnas: Serial, MAC, Model, Type, Firmware, Location, Subscriber, Status, Latency, Uptime%, Acciones
   - PlutoPagination (20 rows per page = 6 páginas)
   - Status badges con renderers
   - Latency con color (green/amber/red)
   - Device type icons

3. **Mobile: Card layout**
   - Cards con info resumida
   - Filtros por status/location/type

4. **Device Form (modal)**
   - Add/Edit device
   - Validaciones básicas
   - Dropdown location
   - Dropdown subscriber (opcional)

5. **Actions menu**
   - View details (abre modal)
   - Edit (abre form)
   - Delete (confirmación)
   - Suspend (acción directa)
   - Reboot (acción directa)

6. **Bulk actions** (opcional)
   - Suspend selected
   - Reboot selected

7. **Export CSV** (simulated - muestra mensaje)

8. **Validar CRUD completo**

---

## 👥 **FASE 9: Subscriber Management Page**
### 🎯 Objetivo: Gestión de clientes

**Pasos:**
1. **Crear `SubscribersPage`**
   - KPIs: Total Subscribers, Active, Suspended, Total BW Allocated

2. **Desktop: PlutoGrid o Cards**
   - Columnas: Name, Email, Service Plan, Device Count, BW Limit, Status, Actions

3. **Mobile: Cards**

4. **Subscriber Form**
   - Add/Edit subscriber
   - Campos básicos

5. **Subscriber Detail Modal**
   - Info completa
   - Lista de devices asignados
   - Botón "Assign Device" (dropdown)
   - Quick actions (suspend, change plan)

6. **Validar asignación de devices**

---

## 📡 **FASE 10: Real-time Monitoring Page**
### 🎯 Objetivo: Métricas en vivo (simuladas)

**Pasos:**
1. **Crear `MonitoringPage`**
   - KPIs: Avg Latency, Avg Throughput, Packet Loss %, Active Devices

2. **Charts Syncfusion**
   - Line chart: Latency over time (last 24h - datos simulados)
   - Line chart: Throughput over time (last 24h)
   - Bar chart: Top 10 devices by bandwidth
   - Donut chart: Devices by status

3. **Live Metrics Panel** (simulated updates cada 5s)
   - Current network load
   - Peak usage time
   - Slowest devices
   - Highest consumers

4. **Validar charts responsive**

---

## ⚙️ **FASE 11: QoS & Bandwidth Management Page**
### 🎯 Objetivo: Políticas de QoS

**Pasos:**
1. **Crear `QoSPage`**
   - KPIs: Total Profiles, Devices with QoS, Avg BW Usage

2. **QoS Profile Cards**
   - Cada profile como card
   - Info: Name, Tier, Download/Upload limits, Priority, Device count

3. **Profile Form**
   - Create/Edit QoS profile

4. **Assign Profile to Devices**
   - Modal con lista de devices
   - Multi-select

5. **Traffic Shaping Widget**
   - Toggle on/off (visual only)
   - Global limits (visual)

6. **Validar asignación de profiles**

---

## 🚨 **FASE 12: Alerts & Incidents Page**
### 🎯 Objetivo: Eventos de red

**Pasos:**
1. **Crear `AlertsPage`**
   - KPIs: Total Alerts, Critical, Warnings, Resolved Today

2. **Alert Cards/Table**
   - Severity indicator
   - Alert type
   - Device serial
   - Location
   - Message
   - Timestamp
   - Status (Active/Resolved)

3. **Alert Actions**
   - Resolve alert
   - Add note
   - View details

4. **Alert Timeline**
   - Visual timeline (últimos 7 días)

5. **Filters**
   - Por severity
   - Por type
   - Por status

6. **Validar resolución de alerts**

---

## 📈 **FASE 13: Network Analytics Page**
### 🎯 Objetivo: Tendencias históricas

**Pasos:**
1. **Crear `AnalyticsPage`**
   - KPIs: Avg Health Score, Total Uptime %, Data Transferred (TB), Peak Consumption

2. **Charts Syncfusion**
   - Area chart: Network consumption over time
   - Line chart: Health score trend
   - Bar chart: Consumption by location
   - Comparison chart: Performance by device type

3. **Filters**
   - Date range picker
   - Location multiselect
   - Device type filter

4. **Export** (simulated)

5. **Validar charts con datos filtrados**

---

## 📝 **FASE 14: Audit Log Page**
### 🎯 Objetivo: Tracking de actividad

**Pasos:**
1. **Crear `AuditPage`**
   - Table/Cards con últimas acciones

2. **Columns**
   - Action
   - Device/Subscriber affected
   - Performed by
   - Timestamp
   - Details (expandable)

3. **Search/Filter**
   - Por action type
   - Por date range

4. **Validar log completo**

---

## ⚙️ **FASE 15: Settings Page**
### 🎯 Objetivo: Configuración del sistema

**Pasos:**
1. **Crear `SettingsPage`**

2. **Network Settings Section**
   - Default QoS profiles (dropdown)
   - Alert thresholds (sliders/inputs)
   - Map refresh interval

3. **Display Settings Section**
   - Theme toggle (redundante, ya está en header)
   - Map tile provider selector (OSM/Satellite)
   - KPI visibility (checkboxes)

4. **Integration Placeholder** (locked)
   - API endpoints (disabled)
   - Webhooks (disabled)
   - Lock icons visible

5. **Validar configuraciones visuales** (no guardan realmente)

---

## 🧪 **FASE 16: Testing y Refinamiento**
### 🎯 Objetivo: Pulir detalles y validar flujos completos

**Pasos:**
1. **Testing de flujos críticos**
   - Suspender device desde Map → Ver cambio en Devices page
   - Limitar BW desde Map → Ver en Device detail
   - Cambiar QoS → Ver en Analytics
   - Resolver alert → Ver contador actualizado

2. **Testing responsive completo**
   - Todas las páginas en desktop (1920x1080)
   - Todas las páginas en mobile (375x667)
   - Transiciones suaves

3. **Validar tema Light/Dark en todas las páginas**

4. **Performance check**
   - 120 markers en mapa sin lag
   - PlutoGrid con 120 rows fluido
   - Charts Syncfusion sin delay

5. **Validar salida a cbluna.com**

6. **Fix de bugs críticos**

---

## 🚀 **FASE 17: Build Final y Deploy Web**
### 🎯 Objetivo: Demo lista para producción

**Pasos:**
1. **Clean build**
   - `flutter clean`
   - `flutter pub get`

2. **Build web release**
   - `flutter build web --release`

3. **Test build local**
   - Servir `build/web/` con servidor HTTP local
   - Validar funcionalidad completa

4. **Deploy** (según hosting elegido)
   - Firebase Hosting / Netlify / Vercel / GitHub Pages

5. **Prueba en producción**

6. **Documentación README** (opcional)

---

## 📊 Resumen de Fases

| Fase | Objetivo | Tiempo Estimado | Estado |
|------|----------|-----------------|---------|
| 0 | Fundación y Limpieza | 30 min | ⏳ Pendiente |
| 1 | Tema y Sistema de Diseño | 45 min | ⏳ Pendiente |
| 2 | Modelos de Datos | 1 hora | ⏳ Pendiente |
| 3 | Mock Data (120 devices) | 2 horas | ⏳ Pendiente |
| 4 | Providers de Estado | 2 horas | ⏳ Pendiente |
| 5 | Routing y Navegación | 1 hora | ⏳ Pendiente |
| 6 | Layout Principal | 2 horas | ⏳ Pendiente |
| 7 | Network Map ⭐ | 4 horas | ⏳ Pendiente |
| 8 | Device Management | 2 horas | ⏳ Pendiente |
| 9 | Subscriber Management | 1.5 horas | ⏳ Pendiente |
| 10 | Real-time Monitoring | 2 horas | ⏳ Pendiente |
| 11 | QoS Management | 1.5 horas | ⏳ Pendiente |
| 12 | Alerts & Incidents | 1.5 horas | ⏳ Pendiente |
| 13 | Network Analytics | 2 horas | ⏳ Pendiente |
| 14 | Audit Log | 1 hora | ⏳ Pendiente |
| 15 | Settings | 1 hora | ⏳ Pendiente |
| 16 | Testing y Refinamiento | 2 horas | ⏳ Pendiente |
| 17 | Build y Deploy | 1 hora | ⏳ Pendiente |
| **TOTAL** | **~27 horas** | **3-4 días efectivos** | |

---

## 📝 Control de Progreso

### ✅ Completadas
- Ninguna aún

### 🔄 En Progreso
- Ninguna aún

### 📋 Notas
- Actualizar estados conforme se completen fases
- Marcar con ✅ cuando se complete cada fase
- Anotar bloqueadores o decisiones importantes

---

## 🎯 Próximo Paso
**Iniciar FASE 0: Fundación y Limpieza**
