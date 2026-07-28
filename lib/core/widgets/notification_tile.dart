import 'package:flutter/material.dart';
import '../../models/notification_model.dart';
import '../utils/formatters.dart';

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onTap;

  const NotificationTile({super.key, required this.notification, this.onTap});

  IconData get _icon {
    switch (notification.type) {
      case NotificationType.expenseCreated:
        return Icons.receipt_long_rounded;
      case NotificationType.budgetNearLimit:
        return Icons.warning_amber_rounded;
      case NotificationType.budgetExceeded:
        return Icons.error_rounded;
      case NotificationType.expenseApproved:
        return Icons.check_circle_rounded;
      case NotificationType.expenseRejected:
        return Icons.cancel_rounded;
      case NotificationType.employeeProfileUpdated:
        return Icons.person_outline_rounded;
    }
  }

  Color _color(BuildContext context) {
    switch (notification.type) {
      case NotificationType.expenseCreated:
        return Theme.of(context).colorScheme.primary;
      case NotificationType.budgetNearLimit:
        return const Color(0xFFF59E0B);
      case NotificationType.budgetExceeded:
        return Theme.of(context).colorScheme.error;
      case NotificationType.expenseApproved:
        return const Color(0xFF10B981);
      case NotificationType.expenseRejected:
        return Theme.of(context).colorScheme.error;
      case NotificationType.employeeProfileUpdated:
        return const Color(0xFF2563EB);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: notification.isRead ? scheme.surface : color.withOpacity(0.05),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border(left: BorderSide(color: color, width: 3.5)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(_icon, color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(notification.title,
                              style: TextStyle(
                                  fontWeight: notification.isRead
                                      ? FontWeight.w600
                                      : FontWeight.bold,
                                  fontSize: 13.5)),
                        ),
                        if (!notification.isRead)
                          Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(left: 6),
                              decoration: BoxDecoration(
                                  color: color, shape: BoxShape.circle)),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(notification.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12.5, color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 6),
                    Text(Formatters.relativeTime(notification.createdAt),
                        style: TextStyle(color: scheme.outline, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
