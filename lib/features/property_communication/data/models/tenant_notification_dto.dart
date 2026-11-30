import '../../domain/tenant_notification.dart';

class TenantNotificationDto {
  final int id;
  final String type;
  final String title;
  final String body;
  final bool read;
  final String createdAt;
  final int? referenceId;

  const TenantNotificationDto({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
    this.referenceId,
  });

  factory TenantNotificationDto.fromJson(Map<String, dynamic> json) {
    return TenantNotificationDto(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      read: json['read'] as bool? ?? false,
      createdAt: json['createdAt'] as String,
      referenceId: (json['referenceId'] as num?)?.toInt(),
    );
  }

  TenantNotification toDomain() => TenantNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    read: read,
    createdAt: DateTime.parse(createdAt).toLocal(),
    referenceId: referenceId,
  );
}
