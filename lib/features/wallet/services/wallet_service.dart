import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../models/wallet_models.dart';

class WalletSnapshot {
  const WalletSnapshot({
    this.cashBalance = 0,
    this.promotionalBalance = 0,
    this.pendingBalance = 0,
    this.transactions = const [],
    this.isConnected = false,
    this.isGatewayAvailable = false,
    this.hasMoreTransactions = false,
    this.statusMessage,
  });

  final double cashBalance;
  final double promotionalBalance;
  final double pendingBalance;
  final List<WalletTransaction> transactions;
  final bool isConnected;
  final bool isGatewayAvailable;
  final bool hasMoreTransactions;
  final String? statusMessage;
}

class WalletTopUpResult {
  const WalletTopUpResult({
    required this.status,
    required this.message,
    this.transaction,
    this.updatedCashBalance,
  });

  final WalletTxStatus status;
  final String message;
  final WalletTransaction? transaction;
  final double? updatedCashBalance;
}

/// Service contract for authoritative server-verified wallet balances,
/// payment-gateway top-up intents, and transaction ledger retrieval.
abstract class WalletService {
  Future<WalletSnapshot> fetchWallet();

  Future<WalletTopUpResult> initiateTopUp({
    required double amount,
    required String method,
    required String idempotencyKey,
  });
}

class OfflineWalletService implements WalletService {
  const OfflineWalletService();

  @override
  Future<WalletSnapshot> fetchWallet() async {
    return const WalletSnapshot(
      isConnected: false,
      isGatewayAvailable: false,
      statusMessage: 'Wallet backend is not connected yet.',
    );
  }

  @override
  Future<WalletTopUpResult> initiateTopUp({
    required double amount,
    required String method,
    required String idempotencyKey,
  }) async {
    return const WalletTopUpResult(
      status: WalletTxStatus.failed,
      message:
          'Payment gateway is not connected yet. No amount was charged or deposited.',
    );
  }
}

class RemoteWalletService implements WalletService {
  const RemoteWalletService(this._client);

  final ApiClient _client;

  @override
  Future<WalletSnapshot> fetchWallet() async {
    final _ = _client;
    return const WalletSnapshot(
      isConnected: false,
      isGatewayAvailable: false,
      statusMessage: 'Wallet backend endpoints are pending configuration.',
    );
  }

  @override
  Future<WalletTopUpResult> initiateTopUp({
    required double amount,
    required String method,
    required String idempotencyKey,
  }) async {
    final _ = _client;
    return const WalletTopUpResult(
      status: WalletTxStatus.failed,
      message: 'Payment gateway endpoints are pending configuration.',
    );
  }
}

final walletServiceProvider = Provider<WalletService>((ref) {
  if (ApiConfig.useMockData) {
    return const OfflineWalletService();
  }
  return RemoteWalletService(ref.watch(apiClientProvider));
});
