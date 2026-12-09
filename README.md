# Covenant

Christian dating and marriage platform for adults across Christian denominations. The mobile application targets Android only.

## Product principles

- Serious relationships and marriage are the primary purpose.
- Faith compatibility and mutual likes determine matching; matching is deterministic.
- Adults aged 18 and above only.
- Privacy, consent, verification, blocking and reporting are foundational.
- **No AI features, AI assistant, AI matching, AI SDKs or AI API integrations are included.**

## Repository layout

- `apps/mobile` — Flutter Android application and widget/unit tests.
- `backend` — NestJS REST/WebSocket API, Prisma schema and migrations.
- `docs` — product, API, security and mobile integration documentation.
- `admin` — future administration application.

## Implemented

### Mobile
- Ivory, burgundy and gold Material 3 design system.
- Splash, welcome, onboarding, registration, sign-in and OTP screens.
- Adult eligibility enforced during registration.
- Secure access/refresh token storage and session restoration.
- Persistent personal profile, Christian faith identity and partner preferences.
- Discover profiles, deterministic likes/passes and mutual matches.
- Conversations, message history and Socket.IO message events.
- Dashboard, bottom navigation, devotional, subscription, notifications, safety, settings and call UI foundations.

### Backend
- NestJS API with PostgreSQL and Prisma.
- Email registration/login with OTP verification and resend, purpose-bound password reset, JWT access tokens, refresh-token rotation and protected account identity.
- Profile, faith, preference, settings and block endpoints.
- Verified-adult discovery, reciprocal preference filtering, persistent swipes and mutual-match creation.
- Match-authorized persistent conversations, paginated messages, Socket.IO events, delivery receipts and privacy-aware read receipts.
- Authenticated member safety-report submission and report history.
- Persistent in-app notifications for mutual matches and new messages, with per-account preferences and read state.
- Authenticated Android push-token registration and revocation endpoints; actual FCM delivery remains pending Firebase configuration.
- CI workflows for backend migrations/tests/build and Flutter analysis/tests.

## Mobile API configuration

Set the deployed backend origin at build time. Do not append `/api/v1`:

```bash
cd apps/mobile
flutter pub get
flutter run --dart-define=COVENANT_API_BASE_URL=https://YOUR-COVENANT-API-HOST
```

For a signed Android release build, configure the release signing credentials and run:

```bash
flutter build apk --release --dart-define=COVENANT_API_BASE_URL=https://YOUR-COVENANT-API-HOST
```

The placeholder host must be replaced with the actual deployed API origin. The repository work does not itself deploy the API or provision production secrets.

## Remaining before public release

- Configure and deploy production PostgreSQL and NestJS API, SMTP OTP delivery and strong secrets.
- Add profile photo upload and private media storage.
- Persist every partner preference shown in the UI, including distance and education.
- Complete server-synchronised privacy settings, logout, account recovery and account deletion.
- Build the administrator moderation queue, review workflows, evidence handling and appeals.
- Configure Firebase Messaging in the Android app and Firebase Admin delivery in the backend; token registration/revocation endpoints are implemented, but push delivery is not yet active.
- Integrate payment provider and enforce subscription entitlements.
- Integrate secure voice/video calling and runtime permissions.
- Record versioned legal consent and finalize privacy/data-retention workflows.
- Run full end-to-end/security tests against a deployed API with two real accounts.
- Produce a signed Android release and complete Google Play preparation.

## Documentation

- `docs/mobile/integration-status.md` — current connected mobile features and limitations.
- `docs/mobile/messaging-transport.md` — messaging transport setup.
- `docs/api/messaging.md` — messaging API.
- `docs/api/profiles-faith-preferences.md` — profile and preference API.
- `docs/api/discovery-and-matching.md` — discovery and matching API.
- `docs/security/authentication-and-otp.md` — authentication and OTP design.

## Important status note

Some secondary screens still contain prototype-only interactions. A CI pass validates code and tests in GitHub Actions; it does not prove production deployment, payment settlement, push delivery or live service availability.
