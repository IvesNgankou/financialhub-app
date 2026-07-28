import '../../models/notification_model.dart';

/// Gère l'émission de notifications.
/// Aujourd'hui : simulation en mémoire (StreamController).
/// Plus tard : branché sur Supabase Realtime (écoute de la table `notifications`).
class NotificationService {
  final _notifications = <NotificationModel>[];

  List<NotificationModel> get all => List.unmodifiable(_notifications);

  Future<NotificationModel> send({
    required String userId,
    required NotificationType type,
    required String title,
    required String message,
  }) async {
    final notification = NotificationModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      userId: userId,
      type: type,
      title: title,
      message: message,
      createdAt: DateTime.now(),
    );
    _notifications.insert(0, notification);
    return notification;
  }
}
