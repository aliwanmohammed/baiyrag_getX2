/// Kinds of entries in the customer's points ledger.
enum PointsTransactionType { earn, redeem, bonus, expire, refund, adjustment }

/// One immutable ledger entry. [points] is signed: positive adds to the
/// balance, negative removes from it.
class PointsTransaction {
  final String id;
  final PointsTransactionType type;
  final int points;
  final DateTime createdAt;
  final String? orderNumber;
  final String? note;

  const PointsTransaction({
    required this.id,
    required this.type,
    required this.points,
    required this.createdAt,
    this.orderNumber,
    this.note,
  });

  bool get isCredit => points >= 0;
}

/// Everything the points screen needs, as computed by the SERVER.
///
/// The client never calculates balances, tiers or money values: it only
/// displays them (the wallet is financial, so the backend is the authority).
class PointsSummary {
  /// Spendable points right now.
  final int balance;

  /// Money value of [balance] (server rule, e.g. 10 points = 1 YER).
  final double redeemableValue;

  /// All points ever earned (never decreases).
  final int lifetimeEarned;

  /// Current tier key: `bronze`, `silver`, `gold` (translated in the UI).
  final String tierId;

  /// Next tier key, or null when the customer is already on the top tier.
  final String? nextTierId;

  /// Points still needed to reach [nextTierId] (null on the top tier).
  final int? pointsToNextTier;

  /// Progress inside the current tier, 0..1.
  final double tierProgress;

  /// Points that will expire soon (0 when none) and when.
  final int expiringPoints;
  final DateTime? expiringAt;

  const PointsSummary({
    required this.balance,
    required this.redeemableValue,
    required this.lifetimeEarned,
    required this.tierId,
    this.nextTierId,
    this.pointsToNextTier,
    this.tierProgress = 0,
    this.expiringPoints = 0,
    this.expiringAt,
  });

  bool get isTopTier => nextTierId == null;
  bool get hasExpiring => expiringPoints > 0 && expiringAt != null;
}
