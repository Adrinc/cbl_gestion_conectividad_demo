import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// Drawer de navegación para móviles
/// Similar al Sidebar pero se cierra automáticamente después de navegar
class MobileNavbar extends StatelessWidget {
  const MobileNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.path;

    return Drawer(
      backgroundColor: const Color(0xFF1E293B), // Surface dark
      child: Column(
        children: [
          // Logo UYFI en Header del Drawer
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A), // Background darker
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/favicon.png',
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'UYFI',
                  style: TextStyle(
                    color: Color(0xFFF1F5F9), // Text primary light
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Network Intelligence',
                  style: TextStyle(
                    color: Color(0xFF94A3B8), // Text secondary
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _MobileNavItem(
                  icon: Icons.map_outlined,
                  label: 'Mapa de Red',
                  route: '/',
                  isActive: currentRoute == '/',
                ),
                _MobileNavItem(
                  icon: Icons.router_outlined,
                  label: 'Dispositivos',
                  route: '/devices',
                  isActive: currentRoute == '/devices',
                ),
                _MobileNavItem(
                  icon: Icons.people_outline,
                  label: 'Suscriptores',
                  route: '/subscribers',
                  isActive: currentRoute == '/subscribers',
                ),
                const Divider(color: Color(0xFF334155), height: 24),
                const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text(
                    'OPERACIONES',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                _MobileNavItem(
                  icon: Icons.monitor_heart_outlined,
                  label: 'Monitoreo',
                  route: '/monitoring',
                  isActive: currentRoute == '/monitoring',
                ),
                _MobileNavItem(
                  icon: Icons.network_check_outlined,
                  label: 'QoS',
                  route: '/qos',
                  isActive: currentRoute == '/qos',
                ),
                _MobileNavItem(
                  icon: Icons.notifications_active_outlined,
                  label: 'Alertas',
                  route: '/alerts',
                  isActive: currentRoute == '/alerts',
                ),
                const Divider(color: Color(0xFF334155), height: 24),
                const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text(
                    'ANÁLISIS',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                _MobileNavItem(
                  icon: Icons.bar_chart_outlined,
                  label: 'Analytics',
                  route: '/analytics',
                  isActive: currentRoute == '/analytics',
                ),
                _MobileNavItem(
                  icon: Icons.history_outlined,
                  label: 'Auditoría',
                  route: '/audit',
                  isActive: currentRoute == '/audit',
                ),
                const Divider(color: Color(0xFF334155), height: 24),
                const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text(
                    'CONFIGURACIÓN',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                _MobileNavItem(
                  icon: Icons.settings_outlined,
                  label: 'Configuración',
                  route: '/settings',
                  isActive: currentRoute == '/settings',
                ),
              ],
            ),
          ),

          // Exit Button
          const Divider(color: Color(0xFF334155), height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF3B82F6), // Primary blue
                      Color(0xFF06B6D4), // Secondary cyan
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3B82F6).withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse('https://cbluna.com/');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        webOnlyWindowName: '_self',
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.exit_to_app, size: 20),
                  label: const Text(
                    'Salir de la Demo',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Item de navegación móvil
/// Cierra automáticamente el drawer después de navegar
class _MobileNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool isActive;

  const _MobileNavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: Icon(
            icon,
            color: isActive
                ? const Color(0xFF3B82F6) // Primary blue
                : const Color(0xFF94A3B8), // Text secondary
            size: 24,
          ),
          title: Text(
            label,
            style: TextStyle(
              color: isActive
                  ? const Color(0xFFF1F5F9) // Text primary light
                  : const Color(0xFF94A3B8), // Text secondary
              fontSize: 15,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          selected: isActive,
          selectedTileColor: const Color(0xFF3B82F6).withOpacity(0.15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: isActive
                ? const BorderSide(
                    color: Color(0xFF3B82F6),
                    width: 2,
                  )
                : BorderSide.none,
          ),
          onTap: () {
            // Navegar y cerrar el drawer
            context.go(route);
            Navigator.of(context).pop(); // Cerrar drawer
          },
        ),
      ),
    );
  }
}
