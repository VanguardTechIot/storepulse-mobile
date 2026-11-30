import 'alert.dart';

abstract class SafetyRepository {
  Future<List<Alert>> getAlerts();

  Future<Alert> getAlert(int alertId);
}
