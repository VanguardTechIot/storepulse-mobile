import 'tenant_notification.dart';

abstract class NotificationsRepository {
  Future<List<TenantNotification>> getNotifications();

  Future<TenantNotification> markAsRead(int notificationId);
}
