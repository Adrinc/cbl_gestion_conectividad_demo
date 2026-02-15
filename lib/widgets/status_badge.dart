import 'package:flutter/material.dart';

/// Badge de estado para dispositivos
/// Muestra icono + texto con colores según el estado
/// Soporta: online, offline, degraded, suspended, rebooting
class StatusBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status);

    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: config.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: config.color,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config.icon,
            size: compact ? 12 : 14,
            color: config.color,
          ),
          SizedBox(width: compact ? 4 : 6),
          Text(
            config.label,
            style: TextStyle(
              color: config.color,
              fontWeight: FontWeight.w600,
              fontSize: compact ? 11 : 12,
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _getStatusConfig(String status) {
    switch (status.toLowerCase()) {
      case 'online':
        return const _StatusConfig(
          color: Color(0xFF059669), // Success green
          icon: Icons.check_circle,
          label: 'ONLINE',
        );
      case 'offline':
        return const _StatusConfig(
          color: Color(0xFFDC2626), // Error red
          icon: Icons.cancel,
          label: 'OFFLINE',
        );
      case 'degraded':
        return const _StatusConfig(
          color: Color(0xFFF59E0B), // Warning amber
          icon: Icons.warning,
          label: 'DEGRADADO',
        );
      case 'suspended':
        return const _StatusConfig(
          color: Color(0xFF64748B), // Neutral gray
          icon: Icons.block,
          label: 'SUSPENDIDO',
        );
      case 'rebooting':
        return const _StatusConfig(
          color: Color(0xFF0EA5E9), // Secondary blue
          icon: Icons.refresh,
          label: 'REINICIANDO',
        );
      default:
        return const _StatusConfig(
          color: Color(0xFF64748B), // Neutral gray
          icon: Icons.help_outline,
          label: 'DESCONOCIDO',
        );
    }
  }
}

/// Configuración de visualización para cada estado
class _StatusConfig {
  final Color color;
  final IconData icon;
  final String label;

  const _StatusConfig({
    required this.color,
    required this.icon,
    required this.label,
  });
}

/// Badge de estado con animación de pulso para estados "en proceso"
/// Usado para 'online' (heartbeat) o 'rebooting' (spinner)
class AnimatedStatusBadge extends StatefulWidget {
  final String status;
  final bool compact;

  const AnimatedStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  State<AnimatedStatusBadge> createState() => _AnimatedStatusBadgeState();
}

class _AnimatedStatusBadgeState extends State<AnimatedStatusBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Solo animar si el estado requiere animación
    if (_shouldAnimate(widget.status)) {
      _controller = AnimationController(
        duration: const Duration(milliseconds: 1200),
        vsync: this,
      )..repeat(reverse: true);

      _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      );
    } else {
      _controller = AnimationController(
        duration: Duration.zero,
        vsync: this,
      );
      _scaleAnimation = const AlwaysStoppedAnimation(1.0);
    }
  }

  bool _shouldAnimate(String status) {
    return status.toLowerCase() == 'online' ||
        status.toLowerCase() == 'rebooting';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldAnimate(widget.status)) {
      return StatusBadge(status: widget.status, compact: widget.compact);
    }

    return ScaleTransition(
      scale: _scaleAnimation,
      child: StatusBadge(status: widget.status, compact: widget.compact),
    );
  }
}
