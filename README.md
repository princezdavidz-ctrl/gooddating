# Covenant

Christian dating and marriage platform for adults across Christian denominations. Flutter mobile application for Android and iOS.

## Product constraints
- Serious relationships and marriage are the primary purpose.
- Matching uses faith compatibility, mutual preferences, and mutual likes.
- Privacy, consent, adult eligibility, verification, blocking, and reporting are foundational.
- **No AI features, AI assistant, AI matching, AI SDKs, or AI API integrations are included.**

## Repository layout
- `apps/mobile`: Flutter client, Android/iOS projects, assets, feature-first Dart source, tests.
- `backend`: NestJS modular API, Prisma schema/migrations, API tests.
- `admin`: future web administration application.
- `docs`: architecture, API, product, and security documentation.
- `.github/workflows`: CI workflows.

### Flutter features
`authentication`, `onboarding`, `profiles`, `faith`, `discovery`, `matching`, `messaging`, `calls`, `devotionals`, `subscriptions`, `notifications`, `safety`, and `settings`.

### Backend modules
`auth`, `users`, `profiles`, `faith`, `preferences`, `discovery`, `likes`, `matches`, `messaging`, `calls`, `devotionals`, `subscriptions`, `payments`, `notifications`, and `safety`.

## Planned mobile stack
Flutter/Dart, Riverpod, GoRouter, Dio, immutable models, and secure token storage.

## Planned backend stack
NestJS, Node.js, PostgreSQL, Prisma, REST APIs, WebSockets, and background jobs.

This initial commit establishes directories only; it does not implement features or configure production services.
