# Covenant mobile integration status

This document distinguishes implemented mobile/backend integration from prototype-only screens. The Android app contains no AI features or AI dependencies.

## Connected foundations

### Authentication
- Registration sends email, password, date of birth and explicit Terms/Privacy acceptance to `POST /api/v1/auth/register`.
- Backend records consent timestamps and configured document versions (`TERMS_VERSION`, `PRIVACY_VERSION`).
- Backend enforces adult eligibility (18+) and sends an email OTP.
- Sign-in calls `POST /api/v1/auth/login`; the backend requires OTP verification for each sign-in.
- OTP verification calls `POST /api/v1/auth/verify-otp` and stores the returned access and refresh tokens using Android secure storage.
- App startup validates the saved access token and rotates the refresh token through `POST /api/v1/auth/refresh` when required.
- The backend exposes protected account identity at `GET /api/v1/auth/me`.

### Profile and preferences
- Personal profile data is persisted through `PUT /api/v1/profile/me`.
- Christian denomination, church attendance and faith values are persisted through `PUT /api/v1/profile/me/faith`.
- Partner preferences are persisted through `PUT /api/v1/profile/me/preferences`.
- Date of birth is captured at registration and is not collected a second time during profile setup.

### Discovery and matches
- Discover retrieves verified, eligible profiles from `GET /api/v1/discovery`.
- Like/pass actions persist through `POST /api/v1/discovery/swipes`.
- Mutual likes create a server-side match; the Matches tab reads `GET /api/v1/matches`.
- The backend applies adult, verification, reciprocal age/faith preference and block rules.

### Account settings and blocking
- Profile visibility, discovery pause, online status and read-receipt settings load from and save to the authenticated settings API.
- Sign-out revokes the refresh session and clears credentials from secure storage.
- Likes, matches and message notification preferences synchronize with the account settings API.
- Persistent in-app notifications are created for mutual matches and new messages; the inbox loads and marks them read through the API.
- Chat blocking and the blocked-members list use persistent block/unblock endpoints; discovery and messaging enforce blocks server-side.
- Chat report submission is connected to the authenticated safety-report API; report history is available through the backend.

### Messaging
- Conversations load from `GET /api/v1/conversations`.
- A conversation is opened from a mutual match through `POST /api/v1/conversations/from-match/:matchId`.
- Message history loads through `GET /api/v1/conversations/:conversationId/messages`.
- The Flutter chat client uses the authenticated Socket.IO `/messaging` namespace for new messages, delivery and read events.
- The backend remains authoritative for sender identity, mutual-match access, block checks and read-receipt privacy.

## Configuration

Set the deployed API origin at build time. Do not include `/api/v1` in the origin:

```bash
cd apps/mobile
flutter pub get
flutter run --dart-define=COVENANT_API_BASE_URL=https://YOUR-COVENANT-API-HOST
```

For a release build:

```bash
flutter build apk --release --dart-define=COVENANT_API_BASE_URL=https://YOUR-COVENANT-API-HOST
```

The backend also needs a production PostgreSQL database, applied Prisma migrations, separate strong JWT secrets, SMTP configuration for OTP delivery, and appropriate CORS/environment settings. No production API host is configured by this repository change.

## Still outstanding

- Profile photo upload and private media storage.
- Implement radius-based distance filtering once verified member coordinates are collected, and add member education fields before enabling education filters.
- Password/account recovery and email-change verification.
- Automatic access-token refresh during an active session after a 401 response.
- Push notification delivery, device-token registration and an administrator moderation queue/workflow.
- Moderation review, evidence handling, escalation and appeal workflows.
- Push notifications and device-token registration.
- Payment provider integration and subscription enforcement.
- Voice/video calling provider and runtime permissions.
- Account recovery, SMS verification, deletion workflow and legal-consent version records.
- Production deployment, secret management, backup/restore and operational monitoring.
- Full integration tests on a deployed API and two real member accounts.
- Signed Android release and Google Play preparation.

## Verification

GitHub Actions runs Flutter dependency resolution, static analysis and Flutter tests. Backend CI separately generates Prisma, applies migrations against a temporary PostgreSQL service, runs backend tests and builds NestJS. A successful CI run does not mean the production API has been deployed.
