import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:uyfi_network_intelligence/pages/pages.dart';
import 'package:uyfi_network_intelligence/services/navigation_service.dart';

/// The route configuration.
final GoRouter router = GoRouter(
  debugLogDiagnostics: true,
  navigatorKey: NavigationService.navigatorKey,
  initialLocation: '/',
  errorBuilder: (context, state) => const PageNotFoundPage(),
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      name: 'root',
      builder: (BuildContext context, GoRouterState state) {
        // Temporary placeholder - will be replaced with Network Map
        return Container(
            color: const Color(0xFF1E3A8A),
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: const Center(
                child: Text(
              'UYFI - Unified Network Intelligence\nComing Soon',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            )));
      },
    ),
  ],
);
