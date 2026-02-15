import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uyfi_network_intelligence/models/models.dart';
import 'package:uyfi_network_intelligence/providers/providers.dart';
import 'package:uyfi_network_intelligence/widgets/widgets.dart';

/// Panel deslizante que muestra detalles completos de un dispositivo
/// Se abre al hacer click en un marker del mapa
class DeviceDetailPanel extends StatefulWidget {
  final Device device;
  final VoidCallback onClose;

  const DeviceDetailPanel({
    super.key,
    required this.device,
    required this.onClose,
  });

  @override
  State<DeviceDetailPanel> createState() => _DeviceDetailPanelState();
}

class _DeviceDetailPanelState extends State<DeviceDetailPanel> {
  final _bandwidthController = TextEditingController();

  @override
  void dispose() {
    _bandwidthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final deviceProvider = context.watch<DeviceProvider>();

    // Obtener device actualizado del provider
    final currentDevice =
        deviceProvider.getDeviceById(widget.device.id) ?? widget.device;

    return Container(
      width: 400,
      height: double.infinity,
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        border: Border(
          left: BorderSide(
            color:
                isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(isDarkMode, currentDevice),

          // Content scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('Información General', isDarkMode, [
                    _buildInfoRow('Serial', currentDevice.serial, isDarkMode),
                    _buildInfoRow('MAC Address', currentDevice.mac, isDarkMode),
                    _buildInfoRow('Modelo', currentDevice.model, isDarkMode),
                    _buildInfoRow(
                        'Firmware', currentDevice.firmware, isDarkMode),
                    _buildInfoRow(
                        'Tipo',
                        currentDevice.type == 'residential'
                            ? 'Residencial'
                            : 'Empresarial',
                        isDarkMode),
                  ]),

                  const SizedBox(height: 24),

                  _buildSection('Estado y Conectividad', isDarkMode, [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Estado:',
                          style: TextStyle(
                            color: isDarkMode
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                            fontSize: 14,
                          ),
                        ),
                        StatusBadge(status: currentDevice.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('IP Address',
                        currentDevice.ipAddress ?? 'N/A', isDarkMode),
                    _buildInfoRow(
                        'Último Heartbeat',
                        _formatHeartbeat(currentDevice.lastHeartbeat),
                        isDarkMode),
                    _buildInfoRow('Uptime',
                        _formatUptime(currentDevice.uptimeSeconds), isDarkMode),
                    _buildInfoRow(
                        'Señal',
                        '${currentDevice.signalStrength.toStringAsFixed(0)} dBm',
                        isDarkMode),
                  ]),

                  const SizedBox(height: 24),

                  _buildSection('Métricas de Red', isDarkMode, [
                    _buildMetricCard(
                        'Latencia',
                        '${currentDevice.latency.toStringAsFixed(0)} ms',
                        Icons.speed,
                        _getLatencyColor(currentDevice.latency),
                        isDarkMode),
                    const SizedBox(height: 12),
                    _buildMetricCard(
                        'Descarga',
                        '${currentDevice.downloadSpeed.toStringAsFixed(1)} Mbps',
                        Icons.download,
                        const Color(0xFF3B82F6),
                        isDarkMode),
                    const SizedBox(height: 12),
                    _buildMetricCard(
                        'Subida',
                        '${currentDevice.uploadSpeed.toStringAsFixed(1)} Mbps',
                        Icons.upload,
                        const Color(0xFF0EA5E9),
                        isDarkMode),
                    const SizedBox(height: 12),
                    _buildMetricCard(
                        'Pérdida de Paquetes',
                        '${currentDevice.packetLoss.toStringAsFixed(2)}%',
                        Icons.warning_amber,
                        _getPacketLossColor(currentDevice.packetLoss),
                        isDarkMode),
                  ]),

                  const SizedBox(height: 24),

                  _buildSection('Configuración', isDarkMode, [
                    _buildInfoRow(
                        'Límite de Ancho de Banda',
                        currentDevice.bandwidthLimit == 0
                            ? 'Sin límite'
                            : '${currentDevice.bandwidthLimit} Mbps',
                        isDarkMode),
                    _buildInfoRow(
                        'Perfil QoS',
                        currentDevice.qosProfileId ?? 'Sin asignar',
                        isDarkMode),
                  ]),

                  const SizedBox(height: 24),

                  // Action Buttons
                  _buildActionButtons(
                      currentDevice, deviceProvider, isDarkMode),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDarkMode, Device device) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF0F172A) : const Color(0xFF1E3A8A),
        border: Border(
          bottom: BorderSide(
            color:
                isDarkMode ? const Color(0xFF334155) : const Color(0xFF1E40AF),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getDeviceIcon(device.model),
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
                  device.serial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  device.model,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: widget.onClose,
            icon: const Icon(Icons.close, color: Colors.white),
            tooltip: 'Cerrar',
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, bool isDarkMode, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color:
                isDarkMode ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isDarkMode
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF64748B),
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: isDarkMode
                    ? const Color(0xFFF1F5F9)
                    : const Color(0xFF0F172A),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
      String label, String value, IconData icon, Color color, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isDarkMode
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
      Device device, DeviceProvider provider, bool isDarkMode) {
    final isRebooting = device.status.toLowerCase() == 'rebooting';
    final isSuspended = device.status.toLowerCase() == 'suspended';
    final isOffline = device.status.toLowerCase() == 'offline';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Acciones',
          style: TextStyle(
            color:
                isDarkMode ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Reboot Button
        ElevatedButton.icon(
          onPressed: isRebooting || isOffline
              ? null
              : () => _handleReboot(device, provider),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0EA5E9),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          icon: const Icon(Icons.refresh, size: 20),
          label: Text(isRebooting ? 'Reiniciando...' : 'Reiniciar Dispositivo'),
        ),

        const SizedBox(height: 12),

        // Suspend/Reactivate Button
        ElevatedButton.icon(
          onPressed: isOffline
              ? null
              : isSuspended
                  ? () => _handleReactivate(device, provider)
                  : () => _handleSuspend(device, provider),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isSuspended ? const Color(0xFF059669) : const Color(0xFF64748B),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          icon: Icon(isSuspended ? Icons.play_arrow : Icons.block, size: 20),
          label: Text(
              isSuspended ? 'Reactivar Dispositivo' : 'Suspender Dispositivo'),
        ),

        const SizedBox(height: 12),

        // Limit Bandwidth Button
        OutlinedButton.icon(
          onPressed: isOffline
              ? null
              : () => _showBandwidthDialog(device, provider, isDarkMode),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFF59E0B),
            side: const BorderSide(color: Color(0xFFF59E0B), width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          icon: const Icon(Icons.speed, size: 20),
          label: const Text('Limitar Ancho de Banda'),
        ),
      ],
    );
  }

  void _handleReboot(Device device, DeviceProvider provider) {
    provider.rebootDevice(device.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reiniciando ${device.serial}...'),
        backgroundColor: const Color(0xFF0EA5E9),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleSuspend(Device device, DeviceProvider provider) {
    provider.suspendDevice(device.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Dispositivo ${device.serial} suspendido'),
        backgroundColor: const Color(0xFF64748B),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleReactivate(Device device, DeviceProvider provider) {
    provider.reactivateDevice(device.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Dispositivo ${device.serial} reactivado'),
        backgroundColor: const Color(0xFF059669),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showBandwidthDialog(
      Device device, DeviceProvider provider, bool isDarkMode) {
    _bandwidthController.text =
        device.bandwidthLimit == 0 ? '' : device.bandwidthLimit.toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        title: const Text('Limitar Ancho de Banda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ingrese el límite de ancho de banda en Mbps:',
              style: TextStyle(
                color: isDarkMode
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 280,
              child: TextField(
                controller: _bandwidthController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Límite (Mbps)',
                  hintText: '0 = Sin límite',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixText: 'Mbps',
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final limit = int.tryParse(_bandwidthController.text) ?? 0;
              provider.limitBandwidth(device.id, limit);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    limit == 0
                        ? 'Límite de ancho de banda removido'
                        : 'Ancho de banda limitado a $limit Mbps',
                  ),
                  backgroundColor: const Color(0xFFF59E0B),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
  }

  String _formatHeartbeat(DateTime? heartbeat) {
    if (heartbeat == null) return 'N/A';

    final now = DateTime.now();
    final diff = now.difference(heartbeat);

    if (diff.inMinutes < 1) return 'Hace ${diff.inSeconds}s';
    if (diff.inHours < 1) return 'Hace ${diff.inMinutes}m';
    if (diff.inDays < 1) return 'Hace ${diff.inHours}h';
    return 'Hace ${diff.inDays}d';
  }

  String _formatUptime(int seconds) {
    final days = seconds ~/ 86400;
    final hours = (seconds % 86400) ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (days > 0) return '${days}d ${hours}h';
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  IconData _getDeviceIcon(String model) {
    final lowerModel = model.toLowerCase();
    if (lowerModel.contains('modem')) return Icons.router;
    if (lowerModel.contains('router')) return Icons.settings_input_antenna;
    if (lowerModel.contains('gateway')) return Icons.hub;
    return Icons.devices;
  }

  Color _getLatencyColor(double latency) {
    if (latency < 20) return const Color(0xFF059669); // Green
    if (latency < 50) return const Color(0xFFF59E0B); // Amber
    return const Color(0xFFDC2626); // Red
  }

  Color _getPacketLossColor(double loss) {
    if (loss < 1) return const Color(0xFF059669); // Green
    if (loss < 5) return const Color(0xFFF59E0B); // Amber
    return const Color(0xFFDC2626); // Red
  }
}
