import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../providers/providers.dart';
import '../../../theme/theme.dart';
import 'package:provider/provider.dart';

class ActionFilterDropdown extends StatelessWidget {
  final Function(String?) onChanged;

  const ActionFilterDropdown({
    super.key,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final auditProvider = context.watch<AuditProvider>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border.all(color: theme.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<String>(
        value: auditProvider.actionFilter,
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, color: theme.primary),
        dropdownColor: theme.surface,
        items: [
          DropdownMenuItem(
            value: 'all',
            child: Text(
              'Todas las acciones',
              style: TextStyle(color: theme.textPrimary),
            ),
          ),
          ...auditProvider.uniqueActions.map((action) {
            final dummyLog = AuditLog(
              id: '',
              action: action,
              performedBy: '',
              timestamp: DateTime.now(),
            );
            return DropdownMenuItem(
              value: action,
              child: Text(
                dummyLog.actionLabel,
                style: TextStyle(color: theme.textPrimary),
              ),
            );
          }),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
