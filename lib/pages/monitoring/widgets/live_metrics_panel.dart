import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/device_provider.dart';
import '../../../theme/theme.dart';
import '../../../helpers/constants.dart';
import 'compact_kpi_card.dart';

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

  /// Formatea valores grandes para móviles (ej: 14770 → 14.8k)
  String _formatValue(double value, String unit, bool isMobile) {
    if (!isMobile || value < 1000) {
      return '${value.toStringAsFixed(0)} $unit';
    }

    // Para valores >= 1000, usar formato k
    final kValue = value / 1000;
    return '${kValue.toStringAsFixed(1)}k $unit';
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final loadColor = _getLoadColor(_currentNetworkLoad);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= mobileSize;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Live indicator y última actualización (sin título)
        Row(
          children: [
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Opacity(
                  opacity: _pulseAnimation.value,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: const Color(0xFF059669), width: 1),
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
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'Última actualización: ${_lastUpdate.hour.toString().padLeft(2, '0')}:${_lastUpdate.minute.toString().padLeft(2, '0')}:${_lastUpdate.second.toString().padLeft(2, '0')}',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Metrics - Layout responsivo (1 columna en móvil, 1x4 en desktop)
        isMobile
            ? Column(
                children: [
                  CompactKpiCard(
                    title: 'Carga de Red Actual',
                    value: '${_currentNetworkLoad.toStringAsFixed(1)}%',
                    icon: Icons.network_check,
                    color: loadColor,
                    showProgress: true,
                    progressValue: _currentNetworkLoad / 100,
                  ),
                  const SizedBox(height: 10),
                  CompactKpiCard(
                    title: 'Hora Pico de Uso',
                    value: _peakUsageTime,
                    icon: Icons.schedule,
                    color: theme.primary,
                    subtitle: ' Mayor tráfico',
                  ),
                  const SizedBox(height: 10),
                  CompactKpiCard(
                    title: 'Dispositivo Más Lento',
                    value: _slowestDevices.isNotEmpty
                        ? '${_slowestDevices.first.value.toStringAsFixed(0)} ms'
                        : 'N/A',
                    icon: Icons.slow_motion_video,
                    color: const Color(0xFFDC2626),
                    subtitle: _slowestDevices.isNotEmpty
                        ? ' ${_slowestDevices.first.serial}'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  CompactKpiCard(
                    title: 'Mayor Consumidor',
                    value: _highestConsumers.isNotEmpty
                        ? '${_highestConsumers.first.value.toStringAsFixed(0)} Mbps'
                        : 'N/A',
                    icon: Icons.trending_up,
                    color: const Color(0xFF0EA5E9),
                    subtitle: _highestConsumers.isNotEmpty
                        ? ' ${_highestConsumers.first.serial}'
                        : null,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: CompactKpiCard(
                      title: 'Carga de Red Actual',
                      value: '${_currentNetworkLoad.toStringAsFixed(1)}%',
                      icon: Icons.network_check,
                      color: loadColor,
                      showProgress: true,
                      progressValue: _currentNetworkLoad / 100,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CompactKpiCard(
                      title: 'Hora Pico de Uso',
                      value: _peakUsageTime,
                      icon: Icons.schedule,
                      color: theme.primary,
                      subtitle: ' Mayor tráfico',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CompactKpiCard(
                      title: 'Dispositivo Más Lento',
                      value: _slowestDevices.isNotEmpty
                          ? '${_slowestDevices.first.value.toStringAsFixed(0)} ms'
                          : 'N/A',
                      icon: Icons.slow_motion_video,
                      color: const Color(0xFFDC2626),
                      subtitle: _slowestDevices.isNotEmpty
                          ? ' ${_slowestDevices.first.serial.substring(0, _slowestDevices.first.serial.length > 12 ? 12 : _slowestDevices.first.serial.length)}'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CompactKpiCard(
                      title: 'Mayor Consumidor',
                      value: _highestConsumers.isNotEmpty
                          ? '${_highestConsumers.first.value.toStringAsFixed(0)} Mbps'
                          : 'N/A',
                      icon: Icons.trending_up,
                      color: const Color(0xFF0EA5E9),
                      subtitle: _highestConsumers.isNotEmpty
                          ? ' ${_highestConsumers.first.serial.substring(0, _highestConsumers.first.serial.length > 12 ? 12 : _highestConsumers.first.serial.length)}'
                          : null,
                    ),
                  ),
                ],
              ),
      ],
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
