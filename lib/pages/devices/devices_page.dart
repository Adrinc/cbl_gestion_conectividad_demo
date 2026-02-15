import 'package:flutter/material.dart';

/// Devices Page - Gestión de dispositivos CPE
/// Placeholder temporal - se implementará en Fase 8
class DevicesPage extends StatelessWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Dispositivos'),
        backgroundColor: const Color(0xFF1E3A8A),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.router_outlined,
              size: 100,
              color: Color(0xFF1E3A8A),
            ),
            SizedBox(height: 20),
            Text(
              'Device Management',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'CRUD de dispositivos con PlutoGrid',
              style: TextStyle(fontSize: 16, color: Color(0xFF475569)),
            ),
          ],
        ),
      ),
    );
  }
}
