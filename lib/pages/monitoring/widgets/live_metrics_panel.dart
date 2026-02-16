import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/device_provider.dart';
import '../../../theme/theme.dart';

/// LiveMetricsPanel - Panel con métricas en tiempo real actualizadas cada 5 segundos
///
/// Muestra:
/// - Current Network Load (%)
/// - Peak Usage Time (HH:MM)
/// - Slowest Devices (top 3 por latencia)
/// - Highest Consumers (top 3 por bandwidth)
///
/// Indicador de actualización con pulse animation
class LiveMetricsPanel extends StatefulWidget {
  const LiveMetricsPanel({super.key});

  @override
  State<LiveMetricsPanel> createState() => _LiveMetricsPanelState();
}

class _LiveMetricsPanelState extends State<LiveMetricsPanel>
    with SingleTickerProviderStateMixin {
  Timer? _updateTimer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  DeviceProvider? _deviceProvider; // Guardar referencia al provider
  bool _isDisposed = false; // Flag para indicar si el widget está disposed

  double _currentNetworkLoad = 0;
  String _peakUsageTime = '';
  List<_DeviceMetric> _slowestDevices = [];
  List<_DeviceMetric> _highestConsumers = [];
  DateTime _lastUpdate = DateTime.now();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Guardar referencia segura al provider
    if (_deviceProvider == null) {
      _deviceProvider = context.read<DeviceProvider>();
      // Inicializar datos la primera vez
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_isDisposed && mounted) {
          setState(() {
            _updateMetrics();
          });
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();

    // Pulse animation controller
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Actualizar cada 5 segundos
    _updateTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_isDisposed || !mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _updateMetrics();
      });
    });
  }

  @override
  void dispose() {
    _isDisposed = true; // Marcar como disposed PRIMERO
    _updateTimer?.cancel();
    _pulseController.stop(); // Detener animación ANTES de disponer
    _pulseController.dispose();
    super.dispose();
  }

  void _updateMetrics() {
    if (_isDisposed || !mounted || _deviceProvider == null) return;

    final deviceProvider = _deviceProvider!;
    final random = Random();

    // Simular network load (40-95%)
    _currentNetworkLoad = 40 + random.nextDouble() * 55;

    // Simular peak usage time (horas pico simuladas)
    final peakHour = random.nextBool() ? 9 : 20; // 9am o 8pm
    final peakMinute = random.nextInt(60);
    _peakUsageTime =
        '${peakHour.toString().padLeft(2, '0')}:${peakMinute.toString().padLeft(2, '0')}';

    // Top 3 slowest devices (mayor latencia)
    final sortedByLatency = deviceProvider.devices.toList()
      ..sort((a, b) => b.latency.compareTo(a.latency));
    _slowestDevices = sortedByLatency.take(3).map((device) {
      return _DeviceMetric(device.serial, device.latency, ' ms');
    }).toList();

    // Top 3 highest consumers (mayor bandwidth)
    final sortedByBandwidth = deviceProvider.devices.toList()
      ..sort((a, b) {
        final aTotal = a.downloadSpeed + a.uploadSpeed;
        final bTotal = b.downloadSpeed + b.uploadSpeed;
        return bTotal.compareTo(aTotal);
      });
    _highestConsumers = sortedByBandwidth.take(3).map((device) {
      final total = device.downloadSpeed + device.uploadSpeed;
      return _DeviceMetric(device.serial, total, ' Mbps');
    }).toList();

    _lastUpdate = DateTime.now();
  }

  Color _getLoadColor(double load) {
    if (load < 60) return const Color(0xFF059669);
    if (load < 80) return const Color(0xFFF59E0B);
    return const Color(0xFFDC2626);
  }

  Widget _buildMetricCard({
    required String title,
    required IconData icon,
    required Widget content,
    required AppTheme theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _buildDeviceList(List<_DeviceMetric> devices, AppTheme theme) {
    if (devices.isEmpty) {
      return Text(
        'No hay datos',
        style: TextStyle(color: theme.textDisabled, fontSize: 12),
      );
    }

    return Column(
      children: devices.map((device) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: theme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  device.serial,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${device.value.toStringAsFixed(1)}${device.unit}',
                style: TextStyle(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final loadColor = _getLoadColor(_currentNetworkLoad);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: theme.textPrimary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with live indicator
          Row(
            children: [
              Icon(Icons.sensors, color: theme.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Métricas en Tiempo Real',
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _pulseAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFF059669), width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF059669),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'LIVE',
                            style: TextStyle(
                              color: Color(0xFF059669),
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Última actualización: ${_lastUpdate.hour.toString().padLeft(2, '0')}:${_lastUpdate.minute.toString().padLeft(2, '0')}:${_lastUpdate.second.toString().padLeft(2, '0')}',
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 11,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),

          // Metrics Grid - Sin Expanded para evitar scroll interno
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio:
                1.8, // Más ancho que alto para contenedores compactos
            children: [
              // Current Network Load
              _buildMetricCard(
                title: 'Carga de Red Actual',
                icon: Icons.network_check,
                theme: theme,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_currentNetworkLoad.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: loadColor,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: _currentNetworkLoad / 100,
                      backgroundColor: theme.border,
                      valueColor: AlwaysStoppedAnimation<Color>(loadColor),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ],
                ),
              ),

              // Peak Usage Time
              _buildMetricCard(
                title: 'Hora Pico de Uso',
                icon: Icons.schedule,
                theme: theme,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _peakUsageTime,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Mayor tráfico de red',
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              // Slowest Devices
              _buildMetricCard(
                title: 'Dispositivos Más Lentos',
                icon: Icons.slow_motion_video,
                theme: theme,
                content: _buildDeviceList(_slowestDevices, theme),
              ),

              // Highest Consumers
              _buildMetricCard(
                title: 'Mayores Consumidores',
                icon: Icons.trending_up,
                theme: theme,
                content: _buildDeviceList(_highestConsumers, theme),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Data class para métricas de device
class _DeviceMetric {
  _DeviceMetric(this.serial, this.value, this.unit);
  final String serial;
  final double value;
  final String unit;
}
