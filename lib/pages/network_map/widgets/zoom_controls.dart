import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/theme/theme.dart';

/// Controles de zoom para el mapa
/// Botones de Zoom In, Zoom Out, y Centrar vista
class ZoomControls extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onCenter;

  const ZoomControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onCenter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: theme.textPrimary.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Zoom In
          _buildZoomButton(
            icon: Icons.add,
            tooltip: 'Acercar',
            onTap: onZoomIn,
            theme: theme,
            isFirst: true,
          ),
          // Divider
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: theme.border,
          ),
          // Zoom Out
          _buildZoomButton(
            icon: Icons.remove,
            tooltip: 'Alejar',
            onTap: onZoomOut,
            theme: theme,
          ),
          // Divider
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: theme.border,
          ),
          // Center
          _buildZoomButton(
            icon: Icons.my_location,
            tooltip: 'Centrar vista',
            onTap: onCenter,
            theme: theme,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    required AppTheme theme,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.vertical(
            top: isFirst ? const Radius.circular(12) : Radius.zero,
            bottom: isLast ? const Radius.circular(12) : Radius.zero,
          ),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(
                top: isFirst ? const Radius.circular(12) : Radius.zero,
                bottom: isLast ? const Radius.circular(12) : Radius.zero,
              ),
            ),
            child: Icon(
              icon,
              color: theme.primary,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}
