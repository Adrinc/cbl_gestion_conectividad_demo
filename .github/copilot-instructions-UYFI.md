# Copilot Instructions — UYFI Demo (Unified Network Operations)

## ⚠️ REGLA CRÍTICA — SOLO WEB (NUNCA DESKTOP)
**NO ejecutar la app en Windows/Mac/Linux como escritorio.**
- ✅ SIEMPRE: `flutter run -d chrome`
- ❌ NUNCA: `flutter run -d windows | -d macos | -d linux`

## 0) Qué es UYFI (qué vendemos con esta demo)
**UYFI** es una **plataforma centralizada de Network Operations** para **ISPs / carriers / redes corporativas multi-sitio**.
Gestiona **CPE** (módems, routers, gateways), **usuarios/suscriptores**, **políticas de acceso**, **orquestación de ancho de banda (QoS)**, **portal cautivo configurable**, **alertas**, **monitoreo y analítica** — todo desde un panel enterprise.

> Esta app es **DEMO**: data hardcodeada, sin backend, sin auth real, sin persistencia en disco.

### Objetivo de la demo (impacto inmediato)
Cuando alguien entra desde cbluna.com debe pensar:
**“Esto es un NOC/ISP panel real: mapa + control + analítica + portal. Todo reacciona.”**

---

## 1) Reglas de alcance (para NO sobre-dimensionar la demo)
### ✅ Sí se implementa (obligatorio)
1) **Command Center (Mapa)** como landing: mapa, clusters por ubicación, markers por estado, panel de detalle, acciones rápidas.
2) **Gestión de CPE**: tabla (desktop) + cards (mobile), CRUD in-memory, acciones masivas básicas.
3) **Suscriptores**: relación suscriptor↔dispositivos, límites por plan, política de acceso (horarios).
4) **QoS & Bandwidth**: perfiles, asignación a dispositivos, “throttle” temporal, todo reactivo.
5) **Portal Cautivo (Branding)**: editor simple + preview (colores, logo placeholder, copy, CTA).
6) **Alertas**: lista con severidad; resolver/añadir nota; generadas por cambios de estado.
7) **Monitoreo / Analítica**: charts con data simulada y derivada de dispositivos (sin servicios externos).
8) **Audit Log**: cada acción clave crea un registro (device_suspended, qos_changed, reboot, etc.).

### ❌ No se implementa (prohibido en esta iteración)
- Login real, roles reales, permisos por rol, multi-tenant real.
- Integraciones reales (SNMP, TR-069, PPPoE, Radius, billing, etc.).
- Exportación real (CSV/PDF) o reportes complejos.
- Heatmap “real” con librerías raras: **hacer heatmap “falso” con círculos/opacity** (ver sección Mapa).

> Si algo no está en el “Sí se implementa”, NO se construye.

---

## 2) Stack y estándares
### Stack
- Flutter (Web)
- `provider` (estado)
- `go_router` (routing)
- `flutter_map` + OSM (mapa)
- `pluto_grid` (tablas desktop)
- `fl_chart` (charts) **(NO usar Syncfusion)**
- `shared_preferences` (solo theme mode)
- `url_launcher` (Salir de la demo a cbluna.com)

### UI Quality Bar (tipo ARXIS)
- Estética: **Stripe/Linear/Datadog** (clean enterprise, no “hacker NOC”).
- Responsive real: Desktop + Mobile (≤768px).
- Dark/Light impecables (sin duplicar toggles).
- Animaciones mínimas: hover, pulse en “live”, skeleton ligero en carga demo.

---

## 3) Flujo de demo (guión de 3 minutos)
Debe existir un botón **“Demo Guide”** en el header que abre un panel con 6 pasos (solo UI).
1) Entras → **Command Center (mapa)** ya “vivo” (KPIs + alertas)
2) Filtras a una ubicación → cluster + KPIs cambian
3) Abres un CPE → **Suspend** o **Reboot** (cambia marker + crea alerta + audit)
4) Abres **Limit Bandwidth** → set 50 Mbps por 10 min (simulado)
5) Vas a **Portal Cautivo** → cambias color/CTA y ves preview
6) Abres **Monitoring/Analytics** → ves gráficas “moverse” (simulado)

> La clave es **reactividad**: una acción debe reflejarse en 3 lugares (mapa + KPIs + alert/audit).

---

## 4) Páginas (Sidebar final)
Sidebar estilo **C: iconos + label + agrupaciones visuales** (super premium).

### Grupo: Overview
- **Command Center** (`/`) — mapa + KPIs + top alerts

### Grupo: Manage
- **Devices (CPE)** (`/devices`)
- **Subscribers** (`/subscribers`)

### Grupo: Optimize
- **QoS & Bandwidth** (`/qos`)
- **Captive Portal** (`/portal`)

### Grupo: Observe
- **Monitoring** (`/monitoring`)
- **Alerts** (`/alerts`)
- **Analytics** (`/analytics`)

### Grupo: Governance
- **Audit Log** (`/audit`)
- **Settings** (`/settings`)

> Sí, son varias páginas, pero cada una es “delgada” y comparte componentes. Mejor 9 páginas limpias que 3 páginas monstruo.

---

## 5) Datos Mock (consistentes y “creíbles”)
Todo vive en `lib/data/mock_data.dart` y **debe ser coherente**.

### Ubicaciones (6)
- Ciudad de México (MX) — grande
- Monterrey (MX) — mediana
- Madrid (ES) — grande
- Miami (US) — mediana
- Bogotá (CO) — pequeña
- Los Ángeles (US) — pequeña

### CPE / Devices (120)
- Tipos: Modem / Router / Gateway
- Segmento: Residential / Business
- Estados:
  - 85% online
  - 8% degraded (latency alta / loss)
  - 5% offline
  - 2% suspended
- Campos mínimos: serial, MAC, modelo, firmware, ubicación, subscriberId?, ip, uptime, RSSI, latency, down/up, loss, bwLimit, qosProfileId.

### Subscribers (100–110)
- Planes: Res 100/200/500, Biz 1G/2.5G/10G (simulados)
- Cada subscriber puede tener 1–3 dispositivos
- `accountStatus`: active / limited / suspended
- **Política de acceso por horario**: (simple) allowedDays + start/end time

### Alerts (derivadas + simuladas)
- `offline`, `high_latency`, `bandwidth_exceeded`, `firmware_update`, `security`
- severidad: info / warning / critical
- “Resolver” cambia `resolved=true` y agrega nota

### Audit Log
Se crea en cada acción:
- reboot_device
- suspend_device / resume_device
- bandwidth_limited / bandwidth_restored
- qos_assigned
- subscriber_policy_changed
- alert_resolved
- portal_branding_changed

---

## 6) Command Center (MAPA) — Página más importante
### Mapa (flutter_map)
- Full map con clusters por ubicación (marcador grande con número).
- Markers por CPE (cuando zoom suficiente o al seleccionar ubicación).
- Colores por estado (según Theme rules).
- Click marker → **Device Detail Drawer** (right side desktop, bottom sheet en mobile).

### Heatmap (sin plugins raros)
Implementar “heatmap visual” usando:
- `CircleLayer` con círculos semitransparentes cuyo radio/opacity depende de consumo.
- Toggle **“Heatmap”** en overlay.
- Esto es suficiente para “wow” sin dependencias frágiles.

### Device Detail Drawer (acciones rápidas)
Debe mostrar info clave + acciones:
- Reboot (30s: rebooting → online)
- Suspend/Resume
- Limit Bandwidth (modal con presets: 25/50/100/200 Mbps + duración)
- Assign QoS profile (dropdown)
- Jump links: “Open in Devices”, “Open Subscriber”

**Cada acción:**
- actualiza el marker
- actualiza KPIs
- genera Alert (cuando aplica)
- genera Audit log

---

## 7) Devices (CPE) — Tabla enterprise
### Desktop
- PlutoGrid con paginación (20 rows)
- Columnas: Serial, MAC, Model, Segment, Firmware, Location, Subscriber, Status badge, Latency, Down/Up, BW Limit, Actions

### Mobile
- Cards con chips (status/location) + acciones rápidas

### Acciones
- CRUD in-memory (Add/Edit/Delete) con modal limpio
- Bulk (solo 2): Suspend selected / Reboot selected
- Filtros: búsqueda + chips status + location

---

## 8) Subscribers — Control real de “quién usa qué”
- Tabla/cards con: nombre, email, plan, device count, bandwidth limit, status
- Detail modal con:
  - lista de devices asignados
  - cambiar plan (simulado)
  - **Access Policy** (horario + días)
  - limitar cuenta (limited) o suspender (suspended)

Cambios deben reflejarse en Devices + Map (si afecta BW o suspensión).

---

## 9) QoS & Bandwidth — Orquestación “creíble”
- QoS profiles (cards): name, tier, down/up caps, priority, devices count
- Asignación a devices (modal multi-select o desde device detail)
- “Temporary Throttle” widget (por ubicación o por device):
  - preset + duración
  - genera audit + (opcional) alerta info

> No simular algoritmos complejos. Solo hacer que parezca real y reaccione.

---

## 10) Captive Portal (Branding) — Super diferencial
Página `/portal` con editor simple:
- Logo placeholder (no upload real; usar 3 opciones mock)
- Primary color picker (3 presets)
- Headline / subheadline (inputs)
- CTA label (input)
- Background style (2 presets: gradient / solid)

A la derecha: **Preview** del portal (card tipo smartphone o mock browser).
Guardar cambios en `PortalBrandingProvider` y registrar en audit.

---

## 11) Monitoring + Analytics (charts “vivos”)
### Charts
- Usar `fl_chart`.
- Data simulada se actualiza cada 3–5s con jitter controlado.
- No usar cientos de charts. 3–5 por página máximo.

### Monitoring (`/monitoring`)
- KPIs: avg latency, avg throughput, packet loss, online %
- 2 line charts (latency, throughput)
- 1 donut/pie (status distribution)
- “Top offenders” list (top 5 latency)

### Analytics (`/analytics`)
- Consumption by location (bar)
- Health score trend (line)
- Device type comparison (bar o donut)
- Filtros simples: location dropdown + range preset (7/30/90 días) (simulado)

---

## 12) Alerts + Audit
### Alerts (`/alerts`)
- Tabla/cards: severity, type, device serial, location, timestamp, status
- “Resolve” + note (modal)
- Filtros: severity + resolved

### Audit (`/audit`)
- Tabla/cards: action, target, performedBy (“Admin”), timestamp, details expandable

---

## 13) Settings (mínimo, enterprise)
- Map refresh interval (UI only)
- Alert thresholds (UI only)
- Default QoS profile (UI only)
- “Demo reset” button (restaura providers a MockData) ✅ muy útil

---

## 14) Theme (Light/Dark)
- Toggle **solo en PageHeader**.
- Guardar preferencia en SharedPreferences (`__theme_mode__`).
- Paleta base (mantener la ya definida en tu tema institucional azul/cyan/púrpura).

Reglas:
- Rojo solo para crítico/offline.
- Verde solo para healthy/online.
- Ámbar solo warnings/degraded.
- Gris suspended/unknown.

---

## 15) Routing (go_router)
Rutas:
- `/` command center
- `/devices`
- `/subscribers`
- `/qos`
- `/portal`
- `/monitoring`
- `/alerts`
- `/analytics`
- `/audit`
- `/settings`
- 404 fallback
- “Salir de la demo” → `https://cbluna.com/` (misma ventana)

**No animations** entre páginas (NoTransitionPage).

---

## 16) Estructura de carpetas (la que se implementa)
```
lib/
├── main.dart
├── data/
│   └── mock_data.dart
├── models/
│   ├── device.dart
│   ├── subscriber.dart
│   ├── location.dart
│   ├── alert.dart
│   ├── qos_profile.dart
│   ├── audit_log.dart
│   └── models.dart
├── providers/
│   ├── navigation_provider.dart
│   ├── theme_provider.dart
│   ├── device_provider.dart
│   ├── subscriber_provider.dart
│   ├── location_provider.dart
│   ├── alert_provider.dart
│   ├── qos_profile_provider.dart
│   ├── analytics_provider.dart
│   └── portal_branding_provider.dart
├── router/
│   └── router.dart
├── theme/
│   └── theme.dart
├── pages/
│   ├── main_container/
│   │   └── main_container_page.dart
│   ├── command_center/
│   │   ├── command_center_page.dart
│   │   └── widgets/
│   ├── devices/
│   │   ├── devices_page.dart
│   │   └── widgets/
│   ├── subscribers/
│   │   ├── subscribers_page.dart
│   │   └── widgets/
│   ├── qos/
│   │   ├── qos_page.dart
│   │   └── widgets/
│   ├── portal/
│   │   ├── portal_page.dart
│   │   └── widgets/
│   ├── monitoring/
│   │   ├── monitoring_page.dart
│   │   └── widgets/
│   ├── alerts/
│   │   ├── alerts_page.dart
│   │   └── widgets/
│   ├── analytics/
│   │   ├── analytics_page.dart
│   │   └── widgets/
│   ├── audit/
│   │   ├── audit_page.dart
│   │   └── widgets/
│   ├── settings/
│   │   ├── settings_page.dart
│   │   └── widgets/
│   └── page_not_found/
│       └── page_not_found.dart
└── widgets/
    ├── sidebar/
    ├── navbar/
    ├── header/
    ├── kpi_card.dart
    ├── status_badge.dart
    ├── demo_guide/
    │   └── demo_guide_panel.dart
    └── maps/
        ├── map_controls.dart
        ├── device_marker.dart
        └── heatmap_circles_layer.dart
```

---

## 17) Build & Deploy
```bash
flutter clean && flutter pub get
flutter run -d chrome
flutter build web --release
```

---

## 18) “Brutal honesty” (para el agente)
Si una decisión aumenta el scope y no mejora el “wow” en 60 segundos, **NO hacerlo**.
Prioridad: **UI impecable + reactividad + mapa + control + portal + analítica**.
