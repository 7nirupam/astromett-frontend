import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../services/rewards_service.dart';

enum RewardLedgerStatus {
  earned('Earned'),
  redeemed('Redeemed'),
  pending('Pending');

  const RewardLedgerStatus(this.label);
  final String label;
}

class RewardOffer {
  const RewardOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.pointsCost,
    required this.walletCreditValue,
  });

  final String id;
  final String title;
  final String description;
  final int pointsCost;
  final double walletCreditValue;
}

class RewardHistoryEntry {
  const RewardHistoryEntry({
    required this.title,
    required this.pointsDelta,
    required this.dateLabel,
    this.status,
  });

  final String title;
  final int pointsDelta;
  final String dateLabel;
  final RewardLedgerStatus? status;

  RewardLedgerStatus get resolvedStatus =>
      status ??
      (pointsDelta >= 0
          ? RewardLedgerStatus.earned
          : RewardLedgerStatus.redeemed);
}

class RewardCampaign {
  const RewardCampaign({
    required this.title,
    required this.subtitle,
    required this.badge,
  });

  final String title;
  final String subtitle;
  final String badge;
}

class RewardsState {
  const RewardsState({
    required this.points,
    required this.referralCode,
    required this.referralsCount,
    required this.offers,
    required this.history,
    required this.campaigns,
    this.referralLink = '',
    this.milestoneTarget = 5,
    this.isLoading = false,
    this.isBackendConnected = false,
    this.errorMessage,
    this.redeemedOfferIds = const {},
  });

  final int points;
  final String referralCode;
  final String referralLink;
  final int referralsCount;
  final int milestoneTarget;
  final List<RewardOffer> offers;
  final List<RewardHistoryEntry> history;
  final List<RewardCampaign> campaigns;
  final bool isLoading;
  final bool isBackendConnected;
  final String? errorMessage;
  final Set<String> redeemedOfferIds;

  RewardsState copyWith({
    int? points,
    String? referralCode,
    String? referralLink,
    int? referralsCount,
    int? milestoneTarget,
    List<RewardOffer>? offers,
    List<RewardHistoryEntry>? history,
    List<RewardCampaign>? campaigns,
    bool? isLoading,
    bool? isBackendConnected,
    String? errorMessage,
    bool clearError = false,
    Set<String>? redeemedOfferIds,
  }) {
    return RewardsState(
      points: points ?? this.points,
      referralCode: referralCode ?? this.referralCode,
      referralLink: referralLink ?? this.referralLink,
      referralsCount: referralsCount ?? this.referralsCount,
      milestoneTarget: milestoneTarget ?? this.milestoneTarget,
      offers: offers ?? this.offers,
      history: history ?? this.history,
      campaigns: campaigns ?? this.campaigns,
      isLoading: isLoading ?? this.isLoading,
      isBackendConnected: isBackendConnected ?? this.isBackendConnected,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      redeemedOfferIds: redeemedOfferIds ?? this.redeemedOfferIds,
    );
  }
}

/// Starts with empty rewards state until backend loyalty service is connected.
class RewardsNotifier extends Notifier<RewardsState> {
  @override
  RewardsState build() {
    return const RewardsState(
      points: 0,
      referralCode: '',
      referralsCount: 0,
      offers: [],
      history: [],
      campaigns: [],
    );
  }

  Future<void> refreshRewards() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final snapshot = await ref.read(rewardsServiceProvider).fetchRewards();
      if (!ref.mounted) return;
      if (!snapshot.isConnected) {
        state = state.copyWith(
          isLoading: false,
          isBackendConnected: false,
          errorMessage:
              snapshot.statusMessage ??
              'Rewards backend is currently unavailable.',
        );
        return;
      }
      state = state.copyWith(
        points: snapshot.points,
        referralCode: snapshot.referralCode,
        referralLink: snapshot.referralLink,
        referralsCount: snapshot.referralsCount,
        milestoneTarget: snapshot.milestoneTarget,
        offers: snapshot.offers,
        history: snapshot.history,
        campaigns: snapshot.campaigns,
        isBackendConnected: true,
        isLoading: false,
        clearError: true,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to sync rewards ledger right now.',
      );
    }
  }

  /// Server-verified redemption flow that refuses local credit inflation
  /// when the backend loyalty service is not connected.
  Future<RewardRedemptionResult> requestRedemption(RewardOffer offer) async {
    if (!state.isBackendConnected) {
      return const RewardRedemptionResult(
        success: false,
        message:
            'Reward redemption requires an active backend connection. No tokens were deducted.',
      );
    }
    final key = 'redeem_${offer.id}_${DateTime.now().microsecondsSinceEpoch}';
    final res = await ref
        .read(rewardsServiceProvider)
        .redeemOffer(offer: offer, idempotencyKey: key);
    if (!ref.mounted || !res.success) return res;

    state = state.copyWith(
      points: res.updatedPoints ?? (state.points - offer.pointsCost),
      redeemedOfferIds: {...state.redeemedOfferIds, offer.id},
      history: res.entry != null
          ? [res.entry!, ...state.history]
          : state.history,
    );
    return res;
  }

  /// Legacy preview/test helper retained strictly for unit tests with seeded state.
  bool redeemOffer(RewardOffer offer) {
    if (state.points < offer.pointsCost) return false;
    state = state.copyWith(
      points: state.points - offer.pointsCost,
      redeemedOfferIds: {...state.redeemedOfferIds, offer.id},
      history: [
        RewardHistoryEntry(
          title: 'Redeemed: ${offer.title}',
          pointsDelta: -offer.pointsCost,
          dateLabel: 'Today',
          status: RewardLedgerStatus.redeemed,
        ),
        ...state.history,
      ],
    );
    ref
        .read(walletProvider.notifier)
        .addPromotionalCredit(offer.walletCreditValue, title: offer.title);
    return true;
  }
}

final rewardsProvider = NotifierProvider<RewardsNotifier, RewardsState>(
  RewardsNotifier.new,
);
