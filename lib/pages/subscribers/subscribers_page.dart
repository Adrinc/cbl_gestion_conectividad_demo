import 'package:flutter/material.dart';

/// Subscribers Page - Gestión de clientes/suscriptores
/// Placeholder temporal - se implementará en Fase 9
class SubscribersPage extends StatelessWidget {
  const SubscribersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Suscriptores'),
        backgroundColor: const Color(0xFF1E3A8A),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 100,
              color: Color(0xFF1E3A8A),
            ),
            SizedBox(height: 20),
            Text(
              'Subscriber Management',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Gestión de clientes y asignación de dispositivos',
              style: TextStyle(fontSize: 16, color: Color(0xFF475569)),
            ),
          ],
        ),
      ),
    );
  }
}
