import 'package:flutter/material.dart';
import '../../../functions/date_time_format.dart' as dtf;
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';
import '../../../helpers/audit_helpers.dart';

class AuditMobileCard extends StatelessWidget {
  final AuditLog log;
  final DeviceProvider deviceProvider;
  final SubscriberProvider subscriberProvider;

  const AuditMobileCard({
    super.key,
    required this.log,
    required this.deviceProvider,
    required this.subscriberProvider,
  });

  Widget _buildDetailRow(
    AppTheme theme,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.textSecondary),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: theme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);

    final device = log.deviceId != null
        ? deviceProvider.devices.firstWhere(
            (d) => d.id == log.deviceId,
            orElse: () => Device(
              id: '',
              serial: 'N/A',
              mac: '',
              model: '',
              type: '',
              firmware: '',
              locationId: '',
              status: '',
              latitude: 0,
              longitude: 0,
              signalStrength: 0,
              latency: 0,
              downloadSpeed: 0,
              uploadSpeed: 0,
              packetLoss: 0,
              bandwidthLimit: 0,
              uptimeSeconds: 0,
            ),
          )
        : null;

    final subscriber = log.subscriberId != null
        ? subscriberProvider.subscribers.firstWhere(
            (s) => s.id == log.subscriberId,
            orElse: () => Subscriber(
              id: '',
              name: 'N/A',
              email: '',
              accountStatus: '',
              servicePlan: '',
              bandwidthLimit: 0,
              deviceIds: [],
              createdAt: DateTime.now(),
            ),
          )
        : null;

    return ExpansionTile(
      tilePadding: const EdgeInsets.all(16),
      backgroundColor: theme.surface,
      collapsedBackgroundColor: theme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.border),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.border),
      ),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          getActionIcon(log.action),
          color: theme.primary,
          size: 20,
        ),
      ),
      title: Text(
        log.actionLabel,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: theme.textPrimary,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            'Por ${log.performedBy} • ${log.getTimeElapsed()}',
            style: TextStyle(
              fontSize: 12,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.background,
            border: Border(
              top: BorderSide(color: theme.border, width: 1),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (device != null)
                _buildDetailRow(
                  theme,
                  'Dispositivo',
                  device.serial,
                  Icons.router,
                ),
              if (subscriber != null)
                _buildDetailRow(
                  theme,
                  'Suscriptor',
                  subscriber.name,
                  Icons.person,
                ),
              _buildDetailRow(
                theme,
                'Fecha/Hora',
                dtf.dateTimeFormat(log.timestamp),
                Icons.access_time,
              ),
              if (log.details != null && log.details!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Detalles:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: log.details!.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '${entry.key}: ${entry.value}',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
