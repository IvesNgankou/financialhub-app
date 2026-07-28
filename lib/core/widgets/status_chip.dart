import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/expense_status.dart';
import '../localization/app_strings.dart';

class StatusChip extends ConsumerWidget {
  final ExpenseStatus status;

  const StatusChip({super.key, required this.status});

  IconData _iconFor(ExpenseStatus status) {
    switch (status) {
      case ExpenseStatus.pending:
        return Icons.schedule_rounded;
      case ExpenseStatus.approved:
        return Icons.check_circle_rounded;
      case ExpenseStatus.rejected:
        return Icons.cancel_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = status.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_iconFor(status), size: 14, color: color),
          const SizedBox(width: 6),
          Text(AppStrings.of(ref, status.label),
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}
