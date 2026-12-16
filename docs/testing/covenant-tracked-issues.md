# Covenant Tracked Testing Issues

## COV-001 - Local Flutter SDK is internally broken

- Severity: CRITICAL
- Status: OPEN
- Area: Mobile test/build environment
- Evidence: `flutter test` reports framework-source compilation errors in `_window_macos.dart`, `_window_win32.dart`, `animation.dart`, `_popup_menu.dart`, and `_tooltip.dart`.
- Example errors:
  - `notifyListeners` is not defined
  - `ValueListenable` is not a type
- Steps:
  1. Run `flutter test` from `apps/mobile`.
  2. SDK/framework source compilation fails before application tests complete.
- Expected: Application tests run against a valid Flutter SDK.
- Actual: Framework compilation fails because the local SDK is incompatible or corrupted.
- Correction: Reinstall or replace `apps/mobile/.flutter-sdk` with a supported stable SDK and rerun dependency resolution and tests.

## COV-002 - AuthController test module lacks PrismaService

- Severity: HIGH
- Status: RESOLVED
- Area: Backend authentication tests
- Evidence: 6 tests fail during setup in [backend/src/auth/auth.controller.spec.ts](../../backend/src/auth/auth.controller.spec.ts).
- Exact failure: Nest cannot resolve `PrismaService` required by `AccessTokenGuard` in `AuthController` testing module setup.
- Steps:
  1. Run `npm test -- --runInBand` in `backend`.
  2. Run `auth.controller.spec.ts`.
- Expected: Testing module compiles with the guard and dependencies mocked or overridden.
- Actual: 6 tests fail before controller assertions execute.
- Correction: Added a mocked `PrismaService` provider to [backend/src/auth/auth.controller.spec.ts](../../backend/src/auth/auth.controller.spec.ts).
- Resolution: Focused rerun passed 6/6 tests on 2026-12-16.

## COV-003 - Render health and auth endpoints time out

- Severity: CRITICAL
- Status: DEPLOYMENT REQUIRED
- Area: Production/deployed backend
- Evidence: Both health and registration endpoints returned HTTP 000 after multiple 20-90 second attempts. The latest 2026-12-16 retry timed out after 45 seconds for health and 20 seconds for registration.
- Steps:
  1. Request `/api/v1/health`.
  2. Request `/api/v1/auth/register` with a valid payload.
- Expected: HTTP health and registration responses.
- Actual: TLS connects, but no HTTP response arrives before timeout.
- Correction: Repository now includes [render.yaml](../../render.yaml), provisioning PostgreSQL, Prisma migration, JWT environment variables, health checks and production start configuration. Apply the Blueprint in Render and configure CORS/SMTP values.
- Local resolution evidence: Local NestJS + PostgreSQL passed health, registration (201), registration OTP (200), login (200), login OTP (200), and protected `/auth/me` (200) on 2026-12-16.

## COV-004 - Flutter static analysis reports 49 issues

- Severity: MEDIUM
- Status: OPEN
- Area: Mobile code quality
- Evidence: `flutter analyze --no-fatal-infos` reports 49 findings.
- Primary pattern: Deprecated Material API imports and deprecated widget properties under the installed Flutter SDK.
- Correction: Review all findings, migrate deprecated APIs, and rerun analysis until the CI command produces no errors or warnings.

## COV-005 - Live account creation/login remain unverified

- Severity: CRITICAL
- Status: LIVE DEPLOYMENT BLOCKED
- Area: Registration, OTP and login
- Evidence: Render health and registration endpoints did not respond on 2026-12-16; registration returned HTTP 000 after a 20-second timeout.
- Dependencies: COV-003
- Expected: Valid registration creates a pending/active account according to backend policy and navigates to OTP verification; OTP `11112` works only in development/test; login sends or validates the login OTP and creates a session.
- Actual: No live result is available.
- Correction: Restore Render availability, configure development/test OTP explicitly, then test registration, OTP, login and session persistence.

## COV-006 - Manual release checklist not executed

- Severity: HIGH
- Status: NOT TESTED
- Area: Android, CRM, security, payments, database and release
- Dependencies: COV-001, COV-003
- Missing verification includes:
  - Registration and login UI
  - Password reset
  - Two-account discovery/matching/messaging
  - Push notifications
  - CRM moderation
  - Account deletion
  - PostgreSQL persistence
  - Security and authorization
  - Signed Android release
- Correction: Run the supplied checklist on a functioning Flutter build and deployed API with real test accounts.
