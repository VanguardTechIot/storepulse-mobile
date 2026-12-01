import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../../iam/data/token_manager.dart';

class PushDevicesService {
  final http.Client _client;
  final TokenManager _tokenManager;

  PushDevicesService(this._tokenManager, {http.Client? client})
    : _client = client ?? http.Client();

  Future<Map<String, String>> _headers() async {
    final token = await _tokenManager.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> registerDevice(String token) async {
    final response = await _client.post(
      Uri.parse('${ApiConfig.baseUrl}/push-devices'),
      headers: await _headers(),
      body: jsonEncode({'token': token}),
    );
    if (response.statusCode != 204) {
      throw Exception(
        'No se pudo activar las notificaciones push (${response.statusCode})',
      );
    }
  }

  Future<void> removeDevice(String token) async {
    final response = await _client.delete(
      Uri.parse(
        '${ApiConfig.baseUrl}/push-devices/${Uri.encodeComponent(token)}',
      ),
      headers: await _headers(),
    );
    if (response.statusCode != 204) {
      throw Exception(
        'No se pudo desactivar las notificaciones push (${response.statusCode})',
      );
    }
  }
}
