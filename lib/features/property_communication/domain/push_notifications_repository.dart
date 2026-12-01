import 'push_message.dart';

abstract class PushNotificationsRepository {
  Future<void> enable();

  Future<void> disable();

  Stream<PushMessage> get received;

  Stream<PushMessage> get opened;

  Future<PushMessage?> initialMessage();
}
