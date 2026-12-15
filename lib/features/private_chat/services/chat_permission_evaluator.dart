import '../../../models/app_enums.dart';
import '../../../models/user_profile.dart';

/// Pure privacy & messaging permission evaluator implementing Section 5.4.
/// Follow relationships and messaging permissions remain strictly separated.
class ChatPermissionEvaluator {
  const ChatPermissionEvaluator._();

  static MessagePermissionDecision evaluate({
    required UserProfile target,
    required bool isTargetFollowingCurrentUser,
    required bool isBlocked,
    required bool hasExistingConversation,
    required bool hasApprovedRequest,
  }) {
    if (isBlocked) {
      return MessagePermissionDecision.blocked;
    }
    if (hasExistingConversation || hasApprovedRequest) {
      return MessagePermissionDecision.allowed;
    }
    return switch (target.messagingPermission) {
      MessagingPermission.everyone => MessagePermissionDecision.allowed,
      MessagingPermission.followedUsers =>
        isTargetFollowingCurrentUser
            ? MessagePermissionDecision.allowed
            : MessagePermissionDecision.requiresRequest,
      MessagingPermission.approvedRequests =>
        MessagePermissionDecision.requiresRequest,
    };
  }
}
