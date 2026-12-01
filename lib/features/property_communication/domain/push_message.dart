class PushMessage {
  final String title;
  final String body;
  final String? type;
  final int? referenceId;

  const PushMessage({
    required this.title,
    required this.body,
    this.type,
    this.referenceId,
  });

  bool get opensAlert => type == 'EMERGENCY_ALERT' && referenceId != null;
}
