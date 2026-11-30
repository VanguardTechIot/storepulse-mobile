import '../../domain/alert.dart';

class AlertDto {
  final int id;
  final int deviceId;
  final String sensorType;
  final double measuredValue;
  final String status;
  final String detectedAt;
  final String? acknowledgedAt;
  final String? resolvedAt;
  final String? resolutionNote;

  const AlertDto({
    required this.id,
    required this.deviceId,
    required this.sensorType,
    required this.measuredValue,
    required this.status,
    required this.detectedAt,
    this.acknowledgedAt,
    this.resolvedAt,
    this.resolutionNote,
  });

  factory AlertDto.fromJson(Map<String, dynamic> json) {
    return AlertDto(
      id: (json['id'] as num).toInt(),
      deviceId: (json['deviceId'] as num).toInt(),
      sensorType: json['sensorType'] as String,
      measuredValue: (json['measuredValue'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String,
      detectedAt: json['detectedAt'] as String,
      acknowledgedAt: json['acknowledgedAt'] as String?,
      resolvedAt: json['resolvedAt'] as String?,
      resolutionNote: json['resolutionNote'] as String?,
    );
  }

  Alert toDomain() => Alert(
    id: id,
    deviceId: deviceId,
    sensorType: sensorType,
    measuredValue: measuredValue,
    status: switch (status) {
      'ACKNOWLEDGED' => AlertStatus.acknowledged,
      'RESOLVED' => AlertStatus.resolved,
      _ => AlertStatus.active,
    },
    detectedAt: DateTime.parse(detectedAt).toLocal(),
    acknowledgedAt: acknowledgedAt == null
        ? null
        : DateTime.parse(acknowledgedAt!).toLocal(),
    resolvedAt: resolvedAt == null
        ? null
        : DateTime.parse(resolvedAt!).toLocal(),
    resolutionNote: resolutionNote,
  );
}
