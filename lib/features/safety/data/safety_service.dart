import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../../iam/data/token_manager.dart';
import 'models/alert_dto.dart';
import 'models/alert_location_dto.dart';

class SafetyService {
  final http.Client _client;
  final TokenManager _tokenManager;

  SafetyService(this._tokenManager, {http.Client? client})
    : _client = client ?? http.Client();

  Future<List<AlertDto>> fetchAlerts() async {
    final data = await _get('/alerts') as List<dynamic>;
    return data.cast<Map<String, dynamic>>().map(AlertDto.fromJson).toList();
  }

  Future<AlertDto> fetchAlert(int alertId) async {
    final data = await _get('/alerts/$alertId') as Map<String, dynamic>;
    return AlertDto.fromJson(data);
  }

  Future<List<MonitoredLocationDevicesDto>> fetchMonitoredLocations() async {
    final data = await _get('/monitored-resources') as List<dynamic>;
    return data
        .cast<Map<String, dynamic>>()
        .map(MonitoredLocationDevicesDto.fromJson)
        .toList();
  }

  Future<List<LocationNameDto>> fetchLocationNames() async {
    final data = await _get('/resources') as List<dynamic>;
    return data
        .cast<Map<String, dynamic>>()
        .map(LocationNameDto.fromJson)
        .toList();
  }

  Future<dynamic> _get(String path) async {
    final token = await _tokenManager.getToken();
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Error al consultar las alertas (${response.statusCode})',
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}
