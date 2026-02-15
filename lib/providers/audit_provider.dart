import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';

class AuditProvider extends ChangeNotifier {
  List<AuditLog> _auditLogs = [];
  String _actionFilter = 'all';
  DateTimeRange? _dateRangeFilter;

  // Getters
  List<AuditLog> get auditLogs => _auditLogs;
  String get actionFilter => _actionFilter;
  DateTimeRange? get dateRangeFilter => _dateRangeFilter;

  // Filtered logs
  List<AuditLog> get filteredAuditLogs {
    var filtered = _auditLogs;

    // Apply action filter
    if (_actionFilter != 'all') {
      filtered = filtered.where((log) => log.action == _actionFilter).toList();
    }

    // Apply date range filter
    if (_dateRangeFilter != null) {
      filtered = filtered.where((log) {
        return log.timestamp.isAfter(_dateRangeFilter!.start) &&
            log.timestamp
                .isBefore(_dateRangeFilter!.end.add(const Duration(days: 1)));
      }).toList();
    }

    return filtered;
  }

  // Statistics
  int get totalActions => _auditLogs.length;

  int get recentActions {
    final twentyFourHoursAgo =
        DateTime.now().subtract(const Duration(hours: 24));
    return _auditLogs
        .where((log) => log.timestamp.isAfter(twentyFourHoursAgo))
        .length;
  }

  Map<String, int> get actionsByType {
    final Map<String, int> counts = {};
    for (var log in _auditLogs) {
      counts[log.action] = (counts[log.action] ?? 0) + 1;
    }
    return counts;
  }

  String get mostFrequentAction {
    if (_auditLogs.isEmpty) return 'N/A';

    final actionCounts = actionsByType;
    String mostFrequent = actionCounts.keys.first;
    int maxCount = actionCounts.values.first;

    for (var entry in actionCounts.entries) {
      if (entry.value > maxCount) {
        maxCount = entry.value;
        mostFrequent = entry.key;
      }
    }

    // Return Spanish label
    return AuditLog(
      id: '',
      action: mostFrequent,
      performedBy: '',
      timestamp: DateTime.now(),
    ).actionLabel;
  }

  List<String> get uniqueActions {
    final actions = _auditLogs.map((log) => log.action).toSet().toList();
    actions.sort();
    return actions;
  }

  // Initialize
  Future<void> initialize() async {
    _auditLogs = List.from(MockData.auditLogs);
    // Sort by timestamp descending (most recent first)
    _auditLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    notifyListeners();
  }

  // Filters
  void setActionFilter(String action) {
    _actionFilter = action;
    notifyListeners();
  }

  void setDateRangeFilter(DateTimeRange? range) {
    _dateRangeFilter = range;
    notifyListeners();
  }

  void clearFilters() {
    _actionFilter = 'all';
    _dateRangeFilter = null;
    notifyListeners();
  }

  // Add new audit log (for future use)
  void addAuditLog(AuditLog log) {
    _auditLogs.insert(0, log); // Insert at beginning (most recent)
    notifyListeners();
  }
}
