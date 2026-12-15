import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/wallet_models.dart';
import '../services/wallet_service.dart';

/// Starts with zero balances and empty ledger until backend wallet syncs.
class WalletNotifier extends Notifier<WalletState> {
  @override
  WalletState build() {
    return const WalletState(
      cashBalance: 0,
      promotionalBalance: 0,
      transactions: [],
    );
  }

  Future<void> refreshWallet() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final snapshot = await ref.read(walletServiceProvider).fetchWallet();
      if (!ref.mounted) return;
      if (!snapshot.isConnected) {
        state = state.copyWith(
          isLoading: false,
          isGatewayAvailable: snapshot.isGatewayAvailable,
          errorMessage:
              snapshot.statusMessage ??
              'Live wallet backend is currently unavailable.',
        );
        return;
      }
      state = state.copyWith(
        cashBalance: snapshot.cashBalance,
        promotionalBalance: snapshot.promotionalBalance,
        pendingBalance: snapshot.pendingBalance,
        transactions: snapshot.transactions,
        isGatewayAvailable: snapshot.isGatewayAvailable,
        hasMoreTransactions: snapshot.hasMoreTransactions,
        isLoading: false,
        lastSyncedAt: DateTime.now(),
        clearError: true,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to sync wallet balance right now.',
      );
    }
  }

  /// Initiates a top-up via [WalletService] using a unique [idempotencyKey].
  /// Never inflates [WalletState.cashBalance] locally when gateway/backend is offline.
  Future<WalletTopUpResult> initiateTopUp({
    required double amount,
    required String method,
  }) async {
    if (amount < 100) {
      return const WalletTopUpResult(
        status: WalletTxStatus.failed,
        message: 'Minimum top-up amount is ₹100.',
      );
    }

    final key = 'idem_${DateTime.now().microsecondsSinceEpoch}';
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await ref
          .read(walletServiceProvider)
          .initiateTopUp(amount: amount, method: method, idempotencyKey: key);
      if (!ref.mounted) return res;

      final nextTxs = res.transaction != null
          ? [res.transaction!, ...state.transactions]
          : state.transactions;
      state = state.copyWith(
        isLoading: false,
        cashBalance: res.status == WalletTxStatus.completed
            ? (res.updatedCashBalance ?? state.cashBalance)
            : state.cashBalance,
        pendingBalance: res.status == WalletTxStatus.pending
            ? state.pendingBalance + amount
            : state.pendingBalance,
        transactions: nextTxs,
      );
      return res;
    } catch (_) {
      if (!ref.mounted) {
        return const WalletTopUpResult(
          status: WalletTxStatus.failed,
          message: 'Unable to reach payment gateway right now.',
        );
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to reach payment gateway right now.',
      );
      return const WalletTopUpResult(
        status: WalletTxStatus.failed,
        message: 'Unable to reach payment gateway right now.',
      );
    }
  }

  /// Internal preview/test helper retained strictly for isolated checkout unit tests.
  void addMoney(double amount, {String method = 'UPI'}) {
    if (amount <= 0) return;
    final tx = WalletTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Added Money via $method',
      category: 'Top-up',
      amount: amount,
      type: WalletTxType.credit,
      status: WalletTxStatus.completed,
      paymentMethod: method,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      cashBalance: state.cashBalance + amount,
      transactions: [tx, ...state.transactions],
    );
  }

  /// Internal preview/test helper retained strictly for isolated promotional unit tests.
  void addPromotionalCredit(double amount, {required String title}) {
    if (amount <= 0) return;
    final tx = WalletTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: 'Promotional Reward',
      amount: amount,
      type: WalletTxType.credit,
      status: WalletTxStatus.completed,
      isPromotional: true,
      paymentMethod: 'Reward Tokens',
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      promotionalBalance: state.promotionalBalance + amount,
      transactions: [tx, ...state.transactions],
    );
  }

  bool deduct(
    double amount, {
    required String title,
    required String category,
  }) {
    if (amount <= 0 || state.cashBalance < amount) return false;
    final tx = WalletTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: category,
      amount: amount,
      type: WalletTxType.debit,
      status: WalletTxStatus.completed,
      paymentMethod: 'Astromett Wallet',
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      cashBalance: state.cashBalance - amount,
      transactions: [tx, ...state.transactions],
    );
    return true;
  }
}

final walletProvider = NotifierProvider<WalletNotifier, WalletState>(
  WalletNotifier.new,
);
