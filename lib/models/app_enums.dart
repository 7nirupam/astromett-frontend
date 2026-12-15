/// Domain-wide enumerations shared across features.
enum UserRole { user, astrologer, admin }

/// Controls who can initiate a private 1-to-1 conversation (Section 5.4).
enum MessagingPermission { everyone, followedUsers, approvedRequests }

enum FollowRelationState { notFollowing, requested, following }

enum VerificationStatus { unverified, pending, verified, rejected, suspended }

enum MessageDeliveryStatus { sending, sent, delivered, read, failed }

enum MessagePermissionDecision { allowed, requiresRequest, restricted, blocked }
