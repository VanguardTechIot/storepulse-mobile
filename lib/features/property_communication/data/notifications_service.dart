import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../../iam/data/token_manager.dart';
import 'models/tenant_notification_dto.dart';

class NotificationsService {
  final http.Client _client;
  final TokenManager _tokenManager;

  NotificationsService(this._tokenManager, {http.Client? client})
    : _client = client ?? http.Client();

  Future<Map<String, String>> _headers() async {
    final token = await _tokenManager.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<TenantNotificationDto>> fetchNotifications() async {
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/tenant-notifications'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Error al consultar las notificaciones (${response.statusCode})',
      );
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return data
        .cast<Map<String, dynamic>>()
        .map(TenantNotificationDto.fromJson)
        .toList();
  }

  Future<TenantNotificationDto> markAsRead(int notificationId) async {
    final response = await _client.patch(
      Uri.parse(
        '${ApiConfig.baseUrl}/tenant-notifications/$notificationId/read',
      ),
      headers: await _headers(),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'No se pudo marcar la notificación como leída (${response.statusCode})',
      );
    }
    return TenantNotificationDto.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }
}
