enum AlertStatus { active, acknowledged, resolved }

class Alert {
  final int id;
  final int deviceId;
  final String sensorType;
  final double measuredValue;
  final AlertStatus status;
  final DateTime detectedAt;
  final DateTime? acknowledgedAt;
  final DateTime? resolvedAt;
  final String? resolutionNote;
  final String? locationName;

  const Alert({
    required this.id,
    required this.deviceId,
    required this.sensorType,
    required this.measuredValue,
    required this.status,
    required this.detectedAt,
    this.acknowledgedAt,
    this.resolvedAt,
    this.resolutionNote,
    this.locationName,
  });

  bool get isOpen => status != AlertStatus.resolved;

  Alert withLocation(String? name) => Alert(
    id: id,
    deviceId: deviceId,
    sensorType: sensorType,
    measuredValue: measuredValue,
    status: status,
    detectedAt: detectedAt,
    acknowledgedAt: acknowledgedAt,
    resolvedAt: resolvedAt,
    resolutionNote: resolutionNote,
    locationName: name,
  );
}
