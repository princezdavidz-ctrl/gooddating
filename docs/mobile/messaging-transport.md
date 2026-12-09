# Flutter messaging integration

The Android Flutter client is connected to the authenticated messaging backend. The integration uses the same backend-issued access token for REST and Socket.IO; the client never supplies a sender ID.

## Components

- `CovenantSessionStore` stores access and refresh tokens in platform secure storage.
- `AuthApiClient` connects registration, login and OTP verification to the backend, restores sessions on app startup, rotates refresh tokens during startup validation and revokes sessions at sign-out.
- `MessagingApiClient` loads conversations, opens a conversation from a mutual match, retrieves paginated message history, reads current account identity and marks conversations read.
- `MessagingSocketClient` connects to the `/messaging` namespace using the access token in the handshake. It joins conversations and sends/receives new messages, delivery and read events.
- Discover and Matches use the backend APIs for eligible profiles, persistent likes/passes and mutual matches.
- Profile and faith data, partner preferences, account visibility, read receipts and notification category preferences are persisted through the profile API.

## Configuration

Set the deployed API origin at build time. Do not include `/api/v1`:

```bash
cd apps/mobile
flutter pub get
flutter run --dart-define=COVENANT_API_BASE_URL=https://YOUR-COVENANT-API-HOST
```

For a release build:

```bash
flutter build apk --release --dart-define=COVENANT_API_BASE_URL=https://YOUR-COVENANT-API-HOST
```

The backend requires production PostgreSQL, applied Prisma migrations, strong separate JWT secrets, SMTP configuration for OTP delivery and appropriate CORS/environment settings.

## Security and behavior

- The backend derives the sender identity from the access token.
- Only active, verified mutual matches can open conversations.
- Blocking is enforced by discovery and messaging APIs.
- Message body length and empty-message validation are enforced by the backend.
- Read receipts respect the recipient's read-receipt preference.
- Socket.IO reconnects automatically; the chat client rejoins its conversation after connection recovery.
- Message attachments are not enabled.

## Remaining

- Production API deployment and environment configuration.
- Automatic refresh-and-retry on an access-token expiry during active API requests (session refresh currently runs during app startup).
- End-to-end tests against a deployed API with two verified accounts.
- Push notifications, attachments, retention controls and distributed Socket.IO scaling.
