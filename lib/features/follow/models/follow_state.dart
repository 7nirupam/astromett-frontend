import '../../../models/app_enums.dart';

class FollowState {
  const FollowState({
    this.followingIds = const {},
    this.followerIds = const {},
    this.sentRequestIds = const {},
    this.incomingRequestIds = const {},
    this.blockedIds = const {},
    this.reportedIds = const {},
  });

  final Set<String> followingIds;
  final Set<String> followerIds;
  final Set<String> sentRequestIds;
  final Set<String> incomingRequestIds;
  final Set<String> blockedIds;
  final Set<String> reportedIds;

  FollowRelationState relationFor(String userId) {
    if (followingIds.contains(userId)) return FollowRelationState.following;
    if (sentRequestIds.contains(userId)) return FollowRelationState.requested;
    return FollowRelationState.notFollowing;
  }

  bool isFollowing(String userId) => followingIds.contains(userId);
  bool isBlocked(String userId) => blockedIds.contains(userId);

  FollowState copyWith({
    Set<String>? followingIds,
    Set<String>? followerIds,
    Set<String>? sentRequestIds,
    Set<String>? incomingRequestIds,
    Set<String>? blockedIds,
    Set<String>? reportedIds,
  }) {
    return FollowState(
      followingIds: followingIds ?? this.followingIds,
      followerIds: followerIds ?? this.followerIds,
      sentRequestIds: sentRequestIds ?? this.sentRequestIds,
      incomingRequestIds: incomingRequestIds ?? this.incomingRequestIds,
      blockedIds: blockedIds ?? this.blockedIds,
      reportedIds: reportedIds ?? this.reportedIds,
    );
  }
}
