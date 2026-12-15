# Astromett Frontend — Backend Integration Readiness & Progress

This frontend implements all 15 feature modules documented in the **Astromett Technical Architecture & Feature Implementation Blueprint (Pages 1–12)** using Flutter (Material 3), Dart, Riverpod (`Flutter UI -> Riverpod Provider -> Repository/Service -> Dio -> FastAPI`), GoRouter, Dio, and WebSocket abstractions.

## Mock vs Live Mode Switch

Controlled via `lib/core/network/api_config.dart`:
- `ASTROMETT_USE_MOCK` (default: `true`)
- `ASTROMETT_API_BASE_URL` (supplied when connecting to FastAPI)
- `ASTROMETT_WS_BASE_URL` (supplied when connecting to WebSocket gateway)

No backend endpoints are invented; remote adapters are isolated behind clean boundaries.

## Integration Boundaries

| Boundary | Location | Purpose |
| :--- | :--- | :--- |
| REST Client & JWT Interceptor | `lib/core/network/api_client.dart` | Attaches `Bearer` token from `SessionStorage`, maps `DioException` to typed `AppException`. |
| Session Token Storage | `lib/core/storage/session_storage.dart` | Swap `InMemorySessionStorage` with encrypted platform storage (`flutter_secure_storage` or Keychain/Keystore). |
| WebSocket Messaging | `lib/core/network/socket_service.dart` | `SocketService` interface + `LiveSocketService` (`web_socket_channel`) for 1-to-1 private chat, typing indicators, read receipts, and astrologer consultations. |
| Authentication | `lib/features/authentication/services/auth_service.dart` | `AuthService` interface for login, registration, OTP verification, password reset, logout, account deletion. |
| AI Assistant Backend Proxy | `lib/features/ai_assistant/services/ai_chat_service.dart` | `AiChatService` (`Dio`-backed FastAPI proxy). AI API keys reside strictly on the backend; personal birth-chart context requires explicit user consent and enforces daily quota limits. |
| Push Notifications | `lib/services/notification_bridge.dart` | `PushNotificationBridge` interface for Firebase Cloud Messaging device token registration & deep-link routing. |
| Media & Object Storage | `lib/services/media_service.dart` | `MediaService` interface for profile photos, verification docs, and permitted chat attachments. |

## Architectural & Policy Rules Enforced in Frontend State

- **No public feed or public chat** anywhere in the navigation tree or screens.
- **Follow != Messaging permission**: `ChatPermissionEvaluator` (`lib/features/private_chat/services/chat_permission_evaluator.dart`) evaluates target `MessagingPermission` (`everyone`, `followedUsers`, `approvedRequests`), blocked status, and prior approvals independently of follow state.
- **Compatibility & AI Disclaimers**: Compatibility reports (`CompatibilityScreen`) and AI responses (`AiChatScreen`, `MessageBubble`) clearly identify AI-generated output and present astrology as interpretive guidance, not guaranteed facts.
- **Wallet Cash vs Promotional Separation**: `WalletState` tracks `cashBalance` and `promotionalBalance` separately (`lib/features/wallet/models/wallet_models.dart`), and reward redemptions credit `promotionalBalance` rather than cash.
- **Separate Astrologer Consultations**: Professional consultations (`lib/features/astrologer/`) remain isolated from user-to-user private chats.
- **Admin Role Guard**: `/admin/*` routes redirect non-admin users back to `/home` in `lib/core/routes/app_router.dart` (backed by backend RBAC in live mode).
