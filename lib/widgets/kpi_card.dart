import 'package:flutter/material.dart';

/// Tarjeta de KPI (Key Performance Indicator)
/// Muestra título, valor grande, icono, color y tendencia opcional
class KPICard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final TrendIndicator? trend;
  final VoidCallback? onTap;

  const KPICard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
    this.trend,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDarkMode
                  ? const Color(0xFF334155)
                  : const Color(0xFFE2E8F0),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.2)
                    : Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Icon + Title
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: isDarkMode
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Trend Indicator
                  if (trend != null) _buildTrendIndicator(trend!),
                ],
              ),

              const SizedBox(height: 16),

              // Value
              Text(
                value,
                style: TextStyle(
                  color: isDarkMode
                      ? const Color(0xFFF1F5F9)
                      : const Color(0xFF0F172A),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
              ),

              // Subtitle (optional)
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: isDarkMode
                        ? const Color(0xFF64748B)
                        : const Color(0xFF94A3B8),
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendIndicator(TrendIndicator trend) {
    IconData trendIcon;
    Color trendColor;

    switch (trend.direction) {
      case TrendDirection.up:
        trendIcon = Icons.arrow_upward;
        trendColor = trend.isPositive
            ? const Color(0xFF059669) // Success green
            : const Color(0xFFDC2626); // Error red
        break;
      case TrendDirection.down:
        trendIcon = Icons.arrow_downward;
        trendColor = trend.isPositive
            ? const Color(0xFF059669) // Success green
            : const Color(0xFFDC2626); // Error red
        break;
      case TrendDirection.neutral:
        trendIcon = Icons.remove;
        trendColor = const Color(0xFF64748B); // Neutral gray
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: trendColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            trendIcon,
            color: trendColor,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            trend.percentage,
            style: TextStyle(
              color: trendColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicador de tendencia para KPI
class TrendIndicator {
  final TrendDirection direction;
  final String percentage;
  final bool isPositive;

  const TrendIndicator({
    required this.direction,
    required this.percentage,
    required this.isPositive,
  });
}

/// Dirección de la tendencia
enum TrendDirection {
  up,
  down,
  neutral,
}
