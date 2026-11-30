class MonitoredLocationDevicesDto {
  final int resourceId;
  final List<int> deviceIds;

  const MonitoredLocationDevicesDto({
    required this.resourceId,
    required this.deviceIds,
  });

  factory MonitoredLocationDevicesDto.fromJson(Map<String, dynamic> json) {
    return MonitoredLocationDevicesDto(
      resourceId: (json['resourceId'] as num).toInt(),
      deviceIds: (json['deviceIds'] as List<dynamic>? ?? [])
          .map((id) => (id as num).toInt())
          .toList(),
    );
  }
}

class LocationNameDto {
  final int id;
  final String name;

  const LocationNameDto({required this.id, required this.name});

  factory LocationNameDto.fromJson(Map<String, dynamic> json) {
    return LocationNameDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
    );
  }
}
