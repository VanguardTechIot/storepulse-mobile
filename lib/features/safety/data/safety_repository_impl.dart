import '../domain/alert.dart';
import '../domain/safety_repository.dart';
import 'safety_service.dart';

class SafetyRepositoryImpl implements SafetyRepository {
  final SafetyService _safetyService;

  SafetyRepositoryImpl(this._safetyService);

  @override
  Future<List<Alert>> getAlerts() async {
    final alerts = await _safetyService.fetchAlerts();
    final locations = await _locationNamesByDevice();
    return alerts
        .map((dto) => dto.toDomain().withLocation(locations[dto.deviceId]))
        .toList()
      ..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
  }

  @override
  Future<Alert> getAlert(int alertId) async {
    final alert = await _safetyService.fetchAlert(alertId);
    final locations = await _locationNamesByDevice();
    return alert.toDomain().withLocation(locations[alert.deviceId]);
  }

  Future<Map<int, String>> _locationNamesByDevice() async {
    final monitored = await _safetyService.fetchMonitoredLocations();
    final names = {
      for (final location in await _safetyService.fetchLocationNames())
        location.id: location.name,
    };
    return {
      for (final location in monitored)
        if (names.containsKey(location.resourceId))
          for (final deviceId in location.deviceIds)
            deviceId: names[location.resourceId]!,
    };
  }
}
