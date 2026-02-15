import 'package:flutter/material.dart';

/// Diálogo informacional sobre capacidades de IA
/// Muestra mensaje sobre integración potencial de asistente de IA
class AIAssistantDialog extends StatelessWidget {
  const AIAssistantDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF8B5CF6), // Accent purple
                  Color(0xFFA78BFA), // Light purple
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.psychology_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Asistente de IA',
                  style: TextStyle(
                    color: isDarkMode
                        ? const Color(0xFFF1F5F9)
                        : const Color(0xFF0F172A),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Network Intelligence',
                  style: TextStyle(
                    color: isDarkMode
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Este sistema puede integrar un asistente de IA para:',
              style: TextStyle(
                color: isDarkMode
                    ? const Color(0xFFF1F5F9)
                    : const Color(0xFF0F172A),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _FeatureItem(
              icon: Icons.auto_graph,
              title: 'Optimización en Tiempo Real',
              description:
                  'Ajustar automáticamente políticas de red basadas en patrones de tráfico.',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 12),
            _FeatureItem(
              icon: Icons.warning_amber_rounded,
              title: 'Predicción de Fallos',
              description:
                  'Detectar anomalías y predecir problemas antes de que afecten el servicio.',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 12),
            _FeatureItem(
              icon: Icons.tune,
              title: 'Recomendaciones de QoS',
              description:
                  'Sugerir perfiles QoS óptimos según el comportamiento de cada dispositivo.',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 12),
            _FeatureItem(
              icon: Icons.insights,
              title: 'Análisis de Patrones',
              description:
                  'Identificar tendencias de consumo y optimizar la asignación de recursos.',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 12),
            _FeatureItem(
              icon: Icons.smart_toy,
              title: 'Automatización Inteligente',
              description:
                  'Tomar decisiones de infraestructura basadas en machine learning.',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF8B5CF6).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Color(0xFF8B5CF6),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Esta es una demostración de las capacidades de la plataforma. La integración de IA se puede personalizar según las necesidades específicas de tu red.',
                      style: TextStyle(
                        color: isDarkMode
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF475569),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Entendido',
            style: TextStyle(
              color: Color(0xFF3B82F6), // Primary blue
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Item de feature con icono y descripción
class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isDarkMode;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF8B5CF6).withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF8B5CF6),
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isDarkMode
                      ? const Color(0xFFF1F5F9)
                      : const Color(0xFF0F172A),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: isDarkMode
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
