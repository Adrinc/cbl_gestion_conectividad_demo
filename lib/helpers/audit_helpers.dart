import 'package:flutter/material.dart';

IconData getActionIcon(String action) {
  switch (action) {
    case 'device_suspended':
      return Icons.block;
    case 'device_reactivated':
      return Icons.check_circle;
    case 'device_rebooted':
      return Icons.refresh;
    case 'qos_changed':
      return Icons.speed;
    case 'bandwidth_limited':
      return Icons.network_check;
    case 'subscriber_created':
      return Icons.person_add;
    case 'subscriber_updated':
      return Icons.person;
    case 'alert_resolved':
      return Icons.notification_important;
    case 'device_assigned':
      return Icons.link;
    case 'device_unassigned':
      return Icons.link_off;
    case 'firmware_updated':
      return Icons.system_update;
    default:
      return Icons.settings;
  }
}
