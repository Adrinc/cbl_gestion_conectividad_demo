import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// Sidebar desktop para navegación principal
/// Muestra logo UYFI, items de navegación con iconos, highlight de ruta activa, botón de salida
class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.path;

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B), // Surface dark
        border: Border(
          right: BorderSide(
            color: const Color(0xFF334155), // Border dark
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo UYFI
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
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
                const SizedBox(height: 12),
                const Text(
                  'UYFI',
                  style: TextStyle(
                    color: Color(0xFFF1F5F9), // Text primary light
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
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

          const Divider(color: Color(0xFF334155), height: 1),
          const SizedBox(height: 16),

          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _SidebarItem(
                  icon: Icons.map_outlined,
                  label: 'Mapa de Red',
                  route: '/',
                  isActive: currentRoute == '/',
                ),
                _SidebarItem(
                  icon: Icons.router_outlined,
                  label: 'Dispositivos',
                  route: '/devices',
                  isActive: currentRoute == '/devices',
                ),
                _SidebarItem(
                  icon: Icons.people_outline,
                  label: 'Suscriptores',
                  route: '/subscribers',
                  isActive: currentRoute == '/subscribers',
                ),
                const SizedBox(height: 8),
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
                _SidebarItem(
                  icon: Icons.monitor_heart_outlined,
                  label: 'Monitoreo',
                  route: '/monitoring',
                  isActive: currentRoute == '/monitoring',
                ),
                _SidebarItem(
                  icon: Icons.network_check_outlined,
                  label: 'QoS',
                  route: '/qos',
                  isActive: currentRoute == '/qos',
                ),
                _SidebarItem(
                  icon: Icons.notifications_active_outlined,
                  label: 'Alertas',
                  route: '/alerts',
                  isActive: currentRoute == '/alerts',
                ),
                const SizedBox(height: 8),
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
                _SidebarItem(
                  icon: Icons.bar_chart_outlined,
                  label: 'Analytics',
                  route: '/analytics',
                  isActive: currentRoute == '/analytics',
                ),
                _SidebarItem(
                  icon: Icons.history_outlined,
                  label: 'Auditoría',
                  route: '/audit',
                  isActive: currentRoute == '/audit',
                ),
                const SizedBox(height: 8),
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
                _SidebarItem(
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
            padding: const EdgeInsets.all(12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () async {
                  final uri = Uri.parse('https://cbluna.com/');
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(
                      uri,
                      webOnlyWindowName: '_self',
                    );
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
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
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.exit_to_app,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Salir de la Demo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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

/// Item individual del sidebar con estado activo/hover
class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool isActive;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.isActive,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.isActive;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              context.go(widget.route);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFF3B82F6)
                        .withOpacity(0.15) // Primary blue transparent
                    : _isHovered
                        ? const Color(0xFF334155) // Border color on hover
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: isActive
                    ? Border.all(
                        color: const Color(0xFF3B82F6), // Primary blue
                        width: 2,
                      )
                    : null,
              ),
              child: Row(
                children: [
                  Icon(
                    widget.icon,
                    color: isActive
                        ? const Color(0xFF3B82F6) // Primary blue
                        : const Color(0xFF94A3B8), // Text secondary
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: isActive
                          ? const Color(0xFFF1F5F9) // Text primary light
                          : const Color(0xFF94A3B8), // Text secondary
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
