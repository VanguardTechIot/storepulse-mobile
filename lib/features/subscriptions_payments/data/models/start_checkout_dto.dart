class StartCheckoutDto {
  final int galleryId;
  final int monitoredUnitCount;
  final int planId;
  final String billingCycle;
  final String successUrl;
  final String cancelUrl;

  const StartCheckoutDto({
    required this.galleryId,
    required this.monitoredUnitCount,
    required this.planId,
    required this.billingCycle,
    required this.successUrl,
    required this.cancelUrl,
  });

  Map<String, dynamic> toJson() => {
    'galleryId': galleryId,
    'monitoredUnitCount': monitoredUnitCount,
    'planId': planId,
    'billingCycle': billingCycle,
    'successUrl': successUrl,
    'cancelUrl': cancelUrl,
  };
}
