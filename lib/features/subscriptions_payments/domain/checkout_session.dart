class CheckoutSession {
  final String sessionId;
  final String url;

  const CheckoutSession({required this.sessionId, required this.url});

  factory CheckoutSession.fromJson(Map<String, dynamic> json) {
    return CheckoutSession(
      sessionId: json['sessionId'] as String,
      url: json['url'] as String,
    );
  }
}
