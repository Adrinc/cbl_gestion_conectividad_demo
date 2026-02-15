import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';
import 'qos_profile_form.dart';
import 'assign_profile_modal.dart';

/// QoSProfileCard - Card que muestra información de un perfil QoS
///
/// Displays:
/// - Profile name
/// - Tier (Residential/Business) badge
/// - Download/Upload limits
/// - Priority badge
/// - Device count
/// - Traffic shaping status
/// - Actions (Edit, Delete, Assign)
class QoSProfileCard extends StatelessWidget {
  final QoSProfile profile;

  const QoSProfileCard({
    super.key,
    required this.profile,
  });

  void _handleEdit(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => QoSProfileForm(profile: profile),
    );
  }

  void _handleDelete(BuildContext context) {
    final qosProvider = Provider.of<QoSProfileProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Perfil QoS'),
        content: Text(
            '¿Estás seguro de eliminar el perfil "${profile.name}"?\n\nEsta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            onPressed: () async {
              try {
                await qosProvider.deleteProfile(profile.id);
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Perfil eliminado exitosamente'),
                      backgroundColor: Color(0xFF059669),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: const Color(0xFFDC2626),
                    ),
                  );
                }
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _handleAssign(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AssignProfileModal(profile: profile),
    );
  }

  Color _getPriorityColor(String priority, AppTheme theme) {
    switch (priority) {
      case 'critical':
        return const Color(0xFFDC2626); // Red
      case 'high':
        return const Color(0xFFF59E0B); // Amber
      case 'medium':
        return theme.secondary; // Blue
      case 'low':
        return theme.neutral; // Gray
      default:
        return theme.neutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final deviceProvider = context.watch<DeviceProvider>();

    // Contar devices usando este profile
    final devicesWithProfile = deviceProvider.devices
        .where((d) => d.qosProfileId == profile.id)
        .length;

    final isBusiness = profile.tier == 'business';
    final priorityColor = _getPriorityColor(profile.priority, theme);

    return Card(
      color: theme.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.border, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Name + Tier Badge
            Row(
              children: [
                Expanded(
                  child: Text(
                    profile.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isBusiness
                        ? theme.accent.withOpacity(0.15)
                        : theme.secondary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isBusiness ? theme.accent : theme.secondary,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    profile.tierLabel,
                    style: TextStyle(
                      color: isBusiness ? theme.accent : theme.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            if (profile.description != null) ...[
              const SizedBox(height: 8),
              Text(
                profile.description!,
                style: TextStyle(
                  fontSize: 13,
                  color: theme.textSecondary,
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Bandwidth Limits
            Row(
              children: [
                Expanded(
                  child: _buildInfoTile(
                    icon: Icons.arrow_downward,
                    label: 'Download',
                    value: '${profile.downloadLimit} Mbps',
                    theme: theme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoTile(
                    icon: Icons.arrow_upward,
                    label: 'Upload',
                    value: '${profile.uploadLimit} Mbps',
                    theme: theme,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Priority + Device Count + Traffic Shaping
            Row(
              children: [
                Expanded(
                  child: _buildInfoTile(
                    icon: Icons.flag,
                    label: 'Prioridad',
                    value: profile.priorityLabel,
                    theme: theme,
                    valueColor: priorityColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoTile(
                    icon: Icons.devices,
                    label: 'Dispositivos',
                    value: '$devicesWithProfile / ${profile.maxDevices}',
                    theme: theme,
                  ),
                ),
              ],
            ),

            if (profile.trafficShaping) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.track_changes,
                    size: 16,
                    color: theme.success,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Traffic Shaping Activo',
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.link, size: 18),
                    label: const Text('Asignar'),
                    onPressed: () => _handleAssign(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.primary,
                      side: BorderSide(color: theme.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.edit, color: theme.primary),
                  onPressed: () => _handleEdit(context),
                  tooltip: 'Editar',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Color(0xFFDC2626)),
                  onPressed: () => _handleDelete(context),
                  tooltip: 'Eliminar',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    required AppTheme theme,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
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
              Icon(icon, size: 16, color: theme.textSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? theme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
