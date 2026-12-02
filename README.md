# Covenant

Christian dating and marriage platform for adults across Christian denominations. Android-only Flutter mobile application.

## Product constraints
- Serious relationships and marriage are the primary purpose.
- Matching uses faith compatibility, mutual preferences, and mutual likes.
- Privacy, consent, adult eligibility (18+), verification, blocking, and reporting are foundational.
- **No AI features, AI assistant, AI matching, AI SDKs, or AI API integrations are included.**

## Mobile implementation
The Flutter application lives in `apps/mobile`.
- Flutter/Dart with Material 3.
- Ivory, burgundy and gold design system.
- Implemented screens: splash, welcome, onboarding, sign-in, registration, OTP prototype, adult eligibility, personal details, Christian identity, profile-photo guidance, partner preferences, the signed-in home dashboard, five-tab bottom navigation, profile discovery, full profile details, local like/pass interactions, deterministic mutual-like matching rules, mutual-match list/detail UI, conversation list, local chat prototype, message status model, block/report prototype controls, call-history and call-setup placeholders, and Safety Centre.
- Authentication actions are UI placeholders until the backend authentication service is implemented.

## Repository layout
- `apps/mobile`: Flutter client, Android project, assets, feature-first Dart source, tests.
- `backend`: planned NestJS modular API, Prisma schema/migrations, API tests.
- `admin`: future web administration application.
- `docs`: architecture, API, product, and security documentation.

## Flutter features
`authentication`, `onboarding`, `profiles`, `faith`, `discovery`, `matching`, `messaging`, `calls`, `devotionals`, `subscriptions`, `notifications`, `safety`, and `settings`.

## Backend modules
`auth`, `users`, `profiles`, `faith`, `preferences`, `discovery`, `likes`, `matches`, `messaging`, `calls`, `devotionals`, `subscriptions`, `payments`, `notifications`, and `safety`.

## Planned backend stack
NestJS, Node.js, PostgreSQL, Prisma, REST APIs, WebSockets, and background jobs.

The mobile UI is being implemented in milestones. Production authentication, persistence, APIs, payments, mutual-match creation, message delivery, attachments, notifications, calling transport, device permissions and server-enforced safety actions are not yet connected. Chat messages entered in the current prototype remain in local memory only.


## Notifications

Notification inbox UI with category filters, read states, and prototype settings. Push delivery and persistence are not connected. See `docs/product/notifications.md`.


## Devotionals

Daily readings, reflection prompts, prayer and session-local journaling/bookmarks. See `docs/product/devotionals.md`.

## Platform scope

Covenant supports Android only. iOS is not in scope.


## Membership

Prototype Free and Covenant Plus tiers, plan selection and billing history UI. Pricing is illustrative; payment is not connected. See `docs/product/subscriptions.md`.


## Settings and account management

Privacy/discovery controls, password-change form, blocked-members view, app preferences, sign-out confirmation and account-deletion warning UI. These are prototype interactions; account security, persistence and server enforcement are not connected. See `docs/product/settings-and-account.md`.


## Backend foundation

A NestJS API foundation now lives in `backend/`, with PostgreSQL/Prisma data models for adult accounts, profiles, faith identity, partner preferences, privacy settings, OTP challenges, refresh sessions and blocks. Health and database-readiness endpoints are included. Authentication flows and production database migrations are not yet implemented. See `backend/README.md`.


## Authentication API

Email registration and login with OTP verification, bcrypt password/OTP hashing, JWT access tokens, single-use refresh-token rotation, protected account endpoint and logout revocation are implemented in `backend/src/auth/`. SMTP credentials and separate JWT secrets must be configured. SMS verification, account recovery, distributed rate limiting and production security validation remain outstanding. See `docs/security/authentication-and-otp.md`.


## Profiles, faith and preferences API

Protected profile, Christian faith identity, partner preferences, privacy settings and blocked-member endpoints are implemented in `backend/src/profiles/`. The API derives the account from the access token and exposes profile completion status. Profile-photo upload awaits a configured private media-storage provider. See `docs/api/profiles-faith-preferences.md`.


## Discovery and matching API

A protected, deterministic discovery API now filters for verified adults with completed profiles, applies reciprocal age and faith preferences, excludes blocked and previously swiped members, records LIKE/PASS actions and creates a match only after mutual likes. See `docs/api/discovery-and-matching.md`. The Prisma Swipe and Match models require a generated client and database migration before deployment.


## Calls and safety

Call history and call setup preview screens, plus the Safety Centre guidance, are implemented. Automated widget coverage has been added for these screens. Voice/video transport, runtime device permissions, reporting submission and server-enforced blocking are not connected. See `docs/product/calls-and-safety.md`.


## Persistent messaging backend

The NestJS API now includes mutual-match-authorized one-to-one conversations, persistent PostgreSQL messages, paginated message history, Socket.IO message delivery, delivery acknowledgements and read receipts that respect each recipient's read-receipt privacy setting. Blocks disable access to the conversation. Apply the new Prisma migration and generate the Prisma client before running the backend. The Flutter messaging screens still need to be connected to these endpoints. See `docs/api/messaging.md`.


## Flutter messaging transport foundation

The Android client now includes secure access-token storage, an authenticated REST client for conversations/messages/read acknowledgements, and a Socket.IO client for live messaging events. The Flutter authentication screens are still prototypes and do not yet persist a real backend-issued session, so the messaging UI is not yet connected to live data. Configure the backend HTTPS origin through `COVENANT_API_BASE_URL` when wiring the real authentication response. See `docs/mobile/messaging-transport.md`.
