/// Entitlement and billing readiness model for Celestial Pass.
/// No fake active subscriptions or unbacked pricing tiers are fabricated here.
class CelestialPassState {
  const CelestialPassState({
    this.isActive = false,
    this.isBillingAvailable = false,
    this.planLabel = 'Monthly Plan',
    this.priceDisplay = 'Pricing pending backend',
    this.expiresAt,
    this.benefits = const [
      'Unlimited compatibility breakdowns',
      '15% off astrologer consultations',
      'Priority match discovery filters',
    ],
  });

  final bool isActive;
  final bool isBillingAvailable;
  final String planLabel;
  final String priceDisplay;
  final DateTime? expiresAt;
  final List<String> benefits;
}
