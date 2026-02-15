import 'package:go_router/go_router.dart';

import 'package:uyfi_network_intelligence/pages/pages.dart';
import 'package:uyfi_network_intelligence/pages/main_container/main_container_page.dart';
import 'package:uyfi_network_intelligence/services/navigation_service.dart';

/// The route configuration.
final GoRouter router = GoRouter(
  debugLogDiagnostics: true,
  navigatorKey: NavigationService.navigatorKey,
  initialLocation: '/',
  errorBuilder: (context, state) => const PageNotFoundPage(),
  routes: <RouteBase>[
    // ShellRoute para envolver todas las páginas con el MainContainerPage
    ShellRoute(
      builder: (context, state, child) {
        // Determinar título según la ruta
        String title;
        List<String>? breadcrumbs;

        switch (state.uri.path) {
          case '/':
            title = 'Mapa de Red';
            break;
          case '/devices':
            title = 'Gestión de Dispositivos';
            breadcrumbs = ['UYFI', 'Dispositivos'];
            break;
          case '/subscribers':
            title = 'Gestión de Suscriptores';
            breadcrumbs = ['UYFI', 'Suscriptores'];
            break;
          case '/monitoring':
            title = 'Monitoreo en Tiempo Real';
            breadcrumbs = ['UYFI', 'Operaciones', 'Monitoreo'];
            break;
          case '/qos':
            title = 'QoS y Ancho de Banda';
            breadcrumbs = ['UYFI', 'Operaciones', 'QoS'];
            break;
          case '/alerts':
            title = 'Alertas e Incidentes';
            breadcrumbs = ['UYFI', 'Operaciones', 'Alertas'];
            break;
          case '/analytics':
            title = 'Análisis de Red';
            breadcrumbs = ['UYFI', 'Análisis', 'Analytics'];
            break;
          case '/audit':
            title = 'Registro de Auditoría';
            breadcrumbs = ['UYFI', 'Análisis', 'Auditoría'];
            break;
          case '/settings':
            title = 'Configuración';
            breadcrumbs = ['UYFI', 'Configuración'];
            break;
          default:
            title = 'UYFI';
        }

        return MainContainerPage(
          title: title,
          breadcrumbs: breadcrumbs,
          child: child,
        );
      },
      routes: [
        // Network Map - Landing Page
        GoRoute(
          path: '/',
          name: 'network_map',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const NetworkMapPage(),
          ),
        ),
        // Device Management
        GoRoute(
          path: '/devices',
          name: 'devices',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const DevicesPage(),
          ),
        ),
        // Subscriber Management
        GoRoute(
          path: '/subscribers',
          name: 'subscribers',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const SubscribersPage(),
          ),
        ),
        // Real-time Monitoring
        GoRoute(
          path: '/monitoring',
          name: 'monitoring',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const MonitoringPage(),
          ),
        ),
        // QoS & Bandwidth
        GoRoute(
          path: '/qos',
          name: 'qos',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const QoSPage(),
          ),
        ),
        // Alerts & Incidents
        GoRoute(
          path: '/alerts',
          name: 'alerts',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const AlertsPage(),
          ),
        ),
        // Network Analytics
        GoRoute(
          path: '/analytics',
          name: 'analytics',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const AnalyticsPage(),
          ),
        ),
        // Audit Log
        GoRoute(
          path: '/audit',
          name: 'audit',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const AuditPage(),
          ),
        ),
        // Settings
        GoRoute(
          path: '/settings',
          name: 'settings',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const SettingsPage(),
          ),
        ),
      ],
    ),
  ],
);
