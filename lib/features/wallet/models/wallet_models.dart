enum WalletTxType { credit, debit, refund }

enum WalletTxStatus { completed, pending, failed, refunded, reversed }

enum WalletTxFilterCategory {
  all('All'),
  money('Money'),
  rewards('Rewards'),
  shopping('Shopping'),
  services('Services');

  const WalletTxFilterCategory(this.label);
  final String label;
}

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.timestamp,
    this.status = WalletTxStatus.completed,
    this.isPromotional = false,
    this.refundNote,
    this.paymentMethod,
    this.gatewayReference,
    this.idempotencyKey,
    this.relatedEntityId,
    this.failureReason,
  });

  final String id;
  final String title;
  final String category;
  final double amount;
  final WalletTxType type;
  final DateTime timestamp;
  final WalletTxStatus status;
  final bool isPromotional;
  final String? refundNote;
  final String? paymentMethod;
  final String? gatewayReference;
  final String? idempotencyKey;
  final String? relatedEntityId;
  final String? failureReason;

  WalletTxFilterCategory get filterCategory {
    final c = category.toLowerCase();
    if (isPromotional || c.contains('reward') || c.contains('token')) {
      return WalletTxFilterCategory.rewards;
    }
    if (c.contains('shop') || c.contains('order')) {
      return WalletTxFilterCategory.shopping;
    }
    if (c.contains('astrologer') ||
        c.contains('consult') ||
        c.contains('service') ||
        c.contains('pass')) {
      return WalletTxFilterCategory.services;
    }
    return WalletTxFilterCategory.money;
  }
}

class WalletState {
  const WalletState({
    required this.cashBalance,
    required this.promotionalBalance,
    required this.transactions,
    this.pendingBalance = 0,
    this.currencyCode = 'INR',
    this.isLoading = false,
    this.isGatewayAvailable = false,
    this.errorMessage,
    this.lastSyncedAt,
    this.hasMoreTransactions = false,
  });

  /// Cash balance (top-ups, validated by backend).
  final double cashBalance;

  /// Promotional rewards tracked separately from cash balance (Section 5.11).
  final double promotionalBalance;

  final List<WalletTransaction> transactions;
  final double pendingBalance;
  final String currencyCode;
  final bool isLoading;
  final bool isGatewayAvailable;
  final String? errorMessage;
  final DateTime? lastSyncedAt;
  final bool hasMoreTransactions;

  double get balance => cashBalance;

  WalletState copyWith({
    double? cashBalance,
    double? promotionalBalance,
    List<WalletTransaction>? transactions,
    double? pendingBalance,
    String? currencyCode,
    bool? isLoading,
    bool? isGatewayAvailable,
    String? errorMessage,
    bool clearError = false,
    DateTime? lastSyncedAt,
    bool? hasMoreTransactions,
  }) {
    return WalletState(
      cashBalance: cashBalance ?? this.cashBalance,
      promotionalBalance: promotionalBalance ?? this.promotionalBalance,
      transactions: transactions ?? this.transactions,
      pendingBalance: pendingBalance ?? this.pendingBalance,
      currencyCode: currencyCode ?? this.currencyCode,
      isLoading: isLoading ?? this.isLoading,
      isGatewayAvailable: isGatewayAvailable ?? this.isGatewayAvailable,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      hasMoreTransactions: hasMoreTransactions ?? this.hasMoreTransactions,
    );
  }
}
