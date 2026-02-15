import 'package:flutter/material.dart';

/// Alerts Page - Gestión de alertas e incidentes de red
/// Placeholder temporal - se implementará en Fase 12
class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas e Incidentes'),
        backgroundColor: const Color(0xFF1E3A8A),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_active_outlined,
              size: 100,
              color: Color(0xFF1E3A8A),
            ),
            SizedBox(height: 20),
            Text(
              'Alerts & Incidents',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Eventos de red, alertas críticas, resolución de incidentes',
              style: TextStyle(fontSize: 16, color: Color(0xFF475569)),
            ),
          ],
        ),
      ),
    );
  }
}
