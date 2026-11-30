class TenantNotification {
  final int id;
  final String type;
  final String title;
  final String body;
  final bool read;
  final DateTime createdAt;
  final int? referenceId;

  const TenantNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
    this.referenceId,
  });

  bool get isEmergencyAlert => type == 'EMERGENCY_ALERT';

  TenantNotification markedAsRead() => TenantNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    read: true,
    createdAt: createdAt,
    referenceId: referenceId,
  );
}
