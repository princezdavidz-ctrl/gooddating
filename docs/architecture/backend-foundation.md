# Backend foundation architecture

## Runtime
- NestJS 10 application, TypeScript strict mode.
- PostgreSQL as the relational datastore.
- Prisma Client as the database access layer.
- REST API prefix: `/api/v1`.
- Configuration loaded from environment variables.

## Initial API endpoints
- `GET /api/v1/health`: process liveness.
- `GET /api/v1/health/ready`: database connectivity readiness.

## Initial data domains
- User account, adult date-of-birth field and account lifecycle.
- Public profile and Christian faith profile.
- Partner preferences and privacy/notification settings.
- OTP challenge records, with code hashes rather than plaintext codes.
- Refresh-session records, with token hashes rather than plaintext tokens.
- Directional user blocks with uniqueness protection.

## Security baseline
Helmet headers, explicit CORS allowlist, strict global request validation, and environment-based secrets are configured. Production must add rate limits, structured audit events, encrypted transport, managed secrets, backup/restore procedures, retention policies, and security monitoring before launch.

OTP issuance/verification, password hashing, JWT signing, refresh rotation, authorization guards, and account deletion are not implemented by this foundation. Do not expose the API publicly as production-ready until those controls are implemented and tested.

## Deployment assumptions
The API is container/Render compatible and binds to `0.0.0.0`. PostgreSQL is expected to be provided separately. The sample environment file contains placeholders only. No AI libraries or AI endpoints are part of the architecture.
