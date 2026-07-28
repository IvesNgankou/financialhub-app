import 'package:uuid/uuid.dart';
import '../../../models/notification_model.dart';

class NotificationRepository {
  static final List<NotificationModel> _notifications = [
    NotificationModel(
      id: 'notif-1',
      userId: 'u-ceo-1',
      type: NotificationType.expenseCreated,
      title: 'Nouvelle dépense à valider',
      message: 'Sarah Nguemo a soumis "Impression flyers" pour 120 FCFA.',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    NotificationModel(
      id: 'notif-1',
      userId: 'u-ceo-1',
      type: NotificationType.expenseCreated,
      title: 'Nouvelle dépense à valider',
      message: 'Ali Oumar a soumis ram de formats pour 8000 FCFA.',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    NotificationModel(
      id: 'notif-2',
      userId: 'u-employee-1',
      type: NotificationType.expenseApproved,
      title: 'Dépense validée',
      message: 'Votre dépense "Campagne Facebook Ads" a été validée.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
  ];

  final _uuid = const Uuid();

  Future<List<NotificationModel>> getByUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _notifications.where((n) => n.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<NotificationModel> send({
    required String userId,
    required NotificationType type,
    required String title,
    required String message,
    String? relatedId,
  }) async {
    final notification = NotificationModel(
      id: _uuid.v4(),
      userId: userId,
      type: type,
      title: title,
      message: message,
      createdAt: DateTime.now(),
      relatedId: relatedId,
    );
    _notifications.insert(0, notification);
    return notification;
  }

  Future<void> markAsRead(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  Future<void> markAllAsRead(String userId) async {
    for (var i = 0; i < _notifications.length; i++) {
      if (_notifications[i].userId == userId) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
  }
}
