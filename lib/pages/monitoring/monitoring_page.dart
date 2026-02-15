import 'package:flutter/material.dart';

/// Monitoring Page - Monitoreo en tiempo real
/// Placeholder temporal - se implementará en Fase 10
class MonitoringPage extends StatelessWidget {
  const MonitoringPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoreo en Tiempo Real'),
        backgroundColor: const Color(0xFF1E3A8A),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.monitor_heart_outlined,
              size: 100,
              color: Color(0xFF1E3A8A),
            ),
            SizedBox(height: 20),
            Text(
              'Real-time Monitoring',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Métricas en vivo: latencia, throughput, packet loss',
              style: TextStyle(fontSize: 16, color: Color(0xFF475569)),
            ),
          ],
        ),
      ),
    );
  }
}
