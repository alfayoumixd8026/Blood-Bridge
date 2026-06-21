class DonorEligibility {
  const DonorEligibility({
    required this.availableToDonate,
    required this.lastDonationAt,
    required this.canApproveDonation,
    required this.canEnableAvailability,
    required this.daysUntilEligible,
  });

  final bool availableToDonate;
  final DateTime? lastDonationAt;
  final bool canApproveDonation;
  final bool canEnableAvailability;
  final int? daysUntilEligible;

  bool get isInCooldown => daysUntilEligible != null && daysUntilEligible! > 0;
}

class DonationCooldown {
  DonationCooldown._();

  static const cooldownDays = 56;

  static DonorEligibility evaluate({
    required bool availableToDonate,
    DateTime? lastDonationAt,
  }) {
    final daysUntilEligible = daysUntilDonationAllowed(lastDonationAt);
    final inCooldown = daysUntilEligible != null && daysUntilEligible > 0;

    return DonorEligibility(
      availableToDonate: availableToDonate,
      lastDonationAt: lastDonationAt,
      canApproveDonation: availableToDonate && !inCooldown,
      canEnableAvailability: !inCooldown,
      daysUntilEligible: daysUntilEligible,
    );
  }

  static int? daysUntilDonationAllowed(DateTime? lastDonationAt) {
    if (lastDonationAt == null) return null;

    final elapsed = DateTime.now().difference(lastDonationAt).inDays;
    final remaining = cooldownDays - elapsed;
    if (remaining <= 0) return null;
    return remaining;
  }
}
