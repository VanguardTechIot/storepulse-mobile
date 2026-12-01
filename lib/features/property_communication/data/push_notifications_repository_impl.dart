import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../domain/push_message.dart';
import '../domain/push_notifications_repository.dart';
import 'push_devices_service.dart';

class PushNotificationsRepositoryImpl implements PushNotificationsRepository {
  final PushDevicesService _service;
  StreamSubscription<String>? _tokenRefresh;
  String? _registeredToken;

  PushNotificationsRepositoryImpl(this._service);

  bool get _available => Firebase.apps.isNotEmpty;

  @override
  Future<void> enable() async {
    if (!_available) return;
    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;
    final token = await messaging.getToken();
    if (token != null) await _register(token);
    _tokenRefresh ??= messaging.onTokenRefresh.listen(
      (token) => _register(token).catchError((_) {}),
    );
  }

  Future<void> _register(String token) async {
    await _service.registerDevice(token);
    _registeredToken = token;
  }

  @override
  Future<void> disable() async {
    await _tokenRefresh?.cancel();
    _tokenRefresh = null;
    final token = _registeredToken;
    _registeredToken = null;
    if (token != null) await _service.removeDevice(token);
  }

  @override
  Stream<PushMessage> get received => _available
      ? FirebaseMessaging.onMessage.map(_toPushMessage)
      : const Stream.empty();

  @override
  Stream<PushMessage> get opened => _available
      ? FirebaseMessaging.onMessageOpenedApp.map(_toPushMessage)
      : const Stream.empty();

  @override
  Future<PushMessage?> initialMessage() async {
    if (!_available) return null;
    final message = await FirebaseMessaging.instance.getInitialMessage();
    return message == null ? null : _toPushMessage(message);
  }

  PushMessage _toPushMessage(RemoteMessage message) => PushMessage(
    title: message.notification?.title ?? 'StorePulse',
    body: message.notification?.body ?? '',
    type: message.data['type'] as String?,
    referenceId: int.tryParse('${message.data['referenceId'] ?? ''}'),
  );
}
