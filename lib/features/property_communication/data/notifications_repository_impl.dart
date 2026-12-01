import '../domain/notifications_repository.dart';
import '../domain/tenant_notification.dart';
import 'notifications_service.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsService _service;

  NotificationsRepositoryImpl(this._service);

  @override
  Future<List<TenantNotification>> getNotifications() async {
    final items = await _service.fetchNotifications();
    return items.map((dto) => dto.toDomain()).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<TenantNotification> markAsRead(int notificationId) async {
    final dto = await _service.markAsRead(notificationId);
    return dto.toDomain();
  }
}
