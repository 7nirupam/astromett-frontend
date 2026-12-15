import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../providers/rewards_provider.dart';

class RewardsSnapshot {
  const RewardsSnapshot({
    this.points = 0,
    this.referralCode = '',
    this.referralLink = '',
    this.referralsCount = 0,
    this.milestoneTarget = 5,
    this.offers = const [],
    this.history = const [],
    this.campaigns = const [],
    this.isConnected = false,
    this.statusMessage,
  });

  final int points;
  final String referralCode;
  final String referralLink;
  final int referralsCount;
  final int milestoneTarget;
  final List<RewardOffer> offers;
  final List<RewardHistoryEntry> history;
  final List<RewardCampaign> campaigns;
  final bool isConnected;
  final String? statusMessage;
}

class RewardRedemptionResult {
  const RewardRedemptionResult({
    required this.success,
    required this.message,
    this.updatedPoints,
    this.entry,
  });

  final bool success;
  final String message;
  final int? updatedPoints;
  final RewardHistoryEntry? entry;
}

/// Server-authoritative contract for referral codes, token balances,
/// milestone progress, and non-withdrawable reward token redemptions.
abstract class RewardsService {
  Future<RewardsSnapshot> fetchRewards();

  Future<RewardRedemptionResult> redeemOffer({
    required RewardOffer offer,
    required String idempotencyKey,
  });
}

class OfflineRewardsService implements RewardsService {
  const OfflineRewardsService();

  @override
  Future<RewardsSnapshot> fetchRewards() async {
    return const RewardsSnapshot(
      isConnected: false,
      statusMessage: 'Rewards & referral backend is not connected yet.',
    );
  }

  @override
  Future<RewardRedemptionResult> redeemOffer({
    required RewardOffer offer,
    required String idempotencyKey,
  }) async {
    return const RewardRedemptionResult(
      success: false,
      message:
          'Reward redemption requires a live backend connection. No tokens were deducted.',
    );
  }
}

class RemoteRewardsService implements RewardsService {
  const RemoteRewardsService(this._client);

  final ApiClient _client;

  @override
  Future<RewardsSnapshot> fetchRewards() async {
    final _ = _client;
    return const RewardsSnapshot(
      isConnected: false,
      statusMessage: 'Rewards endpoints are pending configuration.',
    );
  }

  @override
  Future<RewardRedemptionResult> redeemOffer({
    required RewardOffer offer,
    required String idempotencyKey,
  }) async {
    final _ = _client;
    return const RewardRedemptionResult(
      success: false,
      message: 'Rewards endpoints are pending configuration.',
    );
  }
}

final rewardsServiceProvider = Provider<RewardsService>((ref) {
  if (ApiConfig.useMockData) {
    return const OfflineRewardsService();
  }
  return RemoteRewardsService(ref.watch(apiClientProvider));
});
