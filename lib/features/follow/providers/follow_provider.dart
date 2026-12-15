import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_profile.dart';
import '../models/follow_state.dart';

/// Follow & relationship privacy controller (Section 5.4).
/// Strictly separated from messaging permission.
class FollowNotifier extends Notifier<FollowState> {
  @override
  FollowState build() {
    return const FollowState();
  }

  void toggleFollow(UserProfile target) {
    if (state.isBlocked(target.id)) return;

    final following = Set<String>.from(state.followingIds);
    final sentRequests = Set<String>.from(state.sentRequestIds);

    if (following.contains(target.id)) {
      following.remove(target.id);
    } else if (sentRequests.contains(target.id)) {
      sentRequests.remove(target.id);
    } else if (target.isPrivateProfile) {
      sentRequests.add(target.id);
    } else {
      following.add(target.id);
    }

    state = state.copyWith(
      followingIds: following,
      sentRequestIds: sentRequests,
    );
  }

  void acceptIncomingRequest(String userId) {
    final incoming = Set<String>.from(state.incomingRequestIds)..remove(userId);
    final followers = Set<String>.from(state.followerIds)..add(userId);
    state = state.copyWith(
      incomingRequestIds: incoming,
      followerIds: followers,
    );
  }

  void declineIncomingRequest(String userId) {
    final incoming = Set<String>.from(state.incomingRequestIds)..remove(userId);
    state = state.copyWith(incomingRequestIds: incoming);
  }

  void blockUser(String userId) {
    final blocked = Set<String>.from(state.blockedIds)..add(userId);
    final following = Set<String>.from(state.followingIds)..remove(userId);
    final followers = Set<String>.from(state.followerIds)..remove(userId);
    final sent = Set<String>.from(state.sentRequestIds)..remove(userId);
    final incoming = Set<String>.from(state.incomingRequestIds)..remove(userId);
    state = state.copyWith(
      blockedIds: blocked,
      followingIds: following,
      followerIds: followers,
      sentRequestIds: sent,
      incomingRequestIds: incoming,
    );
  }

  void unblockUser(String userId) {
    final blocked = Set<String>.from(state.blockedIds)..remove(userId);
    state = state.copyWith(blockedIds: blocked);
  }

  void reportUser(String userId) {
    final reported = Set<String>.from(state.reportedIds)..add(userId);
    state = state.copyWith(reportedIds: reported);
  }
}

final followProvider = NotifierProvider<FollowNotifier, FollowState>(
  FollowNotifier.new,
);
