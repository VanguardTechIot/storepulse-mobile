import '../domain/tenant_notification.dart';

sealed class NotificationsState {}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  final List<TenantNotification> notifications;

  NotificationsLoaded(this.notifications);

  int get unreadCount =>
      notifications.where((notification) => !notification.read).length;
}

class NotificationsError extends NotificationsState {
  final String message;
  NotificationsError(this.message);
}
