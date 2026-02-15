import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/helpers/constants.dart';
import 'package:uyfi_network_intelligence/pages/main_container/widgets/sidebar.dart';
import 'package:uyfi_network_intelligence/pages/main_container/widgets/mobile_navbar.dart';
import 'package:uyfi_network_intelligence/pages/main_container/widgets/page_header.dart';

/// Layout principal de la aplicación
/// Envuelve todas las páginas con navegación lateral (Sidebar desktop o Drawer móvil)
class MainContainerPage extends StatelessWidget {
  final Widget child;
  final String title;
  final List<String>? breadcrumbs;
  final bool showHeader;

  const MainContainerPage({
    super.key,
    required this.child,
    required this.title,
    this.breadcrumbs,
    this.showHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < mobileSize;

    return Scaffold(
      // AppBar solo en móvil (con hamburger menu)
      appBar: isMobile
          ? AppBar(
              title: const Text(
                'UYFI',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              backgroundColor: const Color(0xFF1E3A8A), // Primary blue
              foregroundColor: Colors.white,
              elevation: 2,
            )
          : null,

      // Drawer para móvil
      drawer: isMobile ? const MobileNavbar() : null,

      // Body con Sidebar persistente en desktop
      body: Row(
        children: [
          // Sidebar persistente en desktop
          if (!isMobile) const Sidebar(),

          // Área de contenido principal
          Expanded(
            child: Column(
              children: [
                // PageHeader (opcional)
                if (showHeader)
                  PageHeader(
                    title: title,
                    breadcrumbs: breadcrumbs,
                  ),

                // Contenido de la página actual
                Expanded(
                  child: child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
