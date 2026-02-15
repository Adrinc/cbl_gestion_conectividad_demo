import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/pages/main_container/widgets/ai_assistant_dialog.dart';
import 'package:uyfi_network_intelligence/main.dart';

/// Header de página con título, breadcrumbs, botón AI y toggle de tema
class PageHeader extends StatelessWidget {
  final String title;
  final List<String>? breadcrumbs;
  final bool showAIButton;
  final bool showThemeToggle;

  const PageHeader({
    super.key,
    required this.title,
    this.breadcrumbs,
    this.showAIButton = true,
    this.showThemeToggle = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color:
                isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.2)
                : Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Título y Breadcrumbs
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Breadcrumbs (opcional)
                if (breadcrumbs != null && breadcrumbs!.isNotEmpty) ...[
                  Row(
                    children: [
                      for (int i = 0; i < breadcrumbs!.length; i++) ...[
                        Text(
                          breadcrumbs![i],
                          style: TextStyle(
                            color: isDarkMode
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                            fontSize: 13,
                          ),
                        ),
                        if (i < breadcrumbs!.length - 1)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(
                              Icons.chevron_right,
                              size: 16,
                              color: isDarkMode
                                  ? const Color(0xFF64748B)
                                  : const Color(0xFF94A3B8),
                            ),
                          ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                // Título
                Text(
                  title,
                  style: TextStyle(
                    color: isDarkMode
                        ? const Color(0xFFF1F5F9)
                        : const Color(0xFF0F172A),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Botones de acción
          Row(
            children: [
              // Botón AI Assistant
              if (showAIButton) ...[
                _AIAssistantButton(isDarkMode: isDarkMode),
                const SizedBox(width: 12),
              ],

              // Theme Toggle
              if (showThemeToggle) _ThemeToggleButton(isDarkMode: isDarkMode),
            ],
          ),
        ],
      ),
    );
  }
}

/// Botón del Asistente de IA con animación de pulso sutil
class _AIAssistantButton extends StatefulWidget {
  final bool isDarkMode;

  const _AIAssistantButton({required this.isDarkMode});

  @override
  State<_AIAssistantButton> createState() => _AIAssistantButtonState();
}

class _AIAssistantButtonState extends State<_AIAssistantButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: IconButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const AIAssistantDialog(),
          );
        },
        tooltip: 'Asistente de IA',
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF8B5CF6), // Accent purple
                const Color(0xFFA78BFA), // Light purple
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8B5CF6).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.psychology_outlined,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }
}

/// Botón de toggle de tema
class _ThemeToggleButton extends StatelessWidget {
  final bool isDarkMode;

  const _ThemeToggleButton({required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        final newMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
        MyApp.of(context).setThemeMode(newMode);
      },
      tooltip: isDarkMode ? 'Modo Claro' : 'Modo Oscuro',
      icon: Icon(
        isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        color: isDarkMode
            ? const Color(0xFFF59E0B) // Warning amber (sun)
            : const Color(0xFF3B82F6), // Primary blue (moon)
        size: 22,
      ),
    );
  }
}
