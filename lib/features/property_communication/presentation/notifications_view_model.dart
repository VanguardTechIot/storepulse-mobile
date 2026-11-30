import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/notifications_repository.dart';
import '../domain/tenant_notification.dart';
import 'notifications_state.dart';

class NotificationsViewModel extends Cubit<NotificationsState> {
  final NotificationsRepository _repository;

  NotificationsViewModel(this._repository) : super(NotificationsInitial());

  Future<void> load() async {
    emit(NotificationsLoading());
    try {
      emit(NotificationsLoaded(await _repository.getNotifications()));
    } catch (e) {
      emit(NotificationsError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> markAsRead(TenantNotification notification) async {
    if (notification.read) return;
    final current = state;
    if (current is! NotificationsLoaded) return;
    emit(
      NotificationsLoaded([
        for (final item in current.notifications)
          item.id == notification.id ? item.markedAsRead() : item,
      ]),
    );
    try {
      await _repository.markAsRead(notification.id);
    } catch (_) {
      emit(current);
    }
  }
}
