# Covenant API

NestJS + PostgreSQL + Prisma backend foundation for the Covenant Android application.

## Requirements
- Node.js 20+
- npm
- PostgreSQL 15+

## Local setup
1. Copy `.env.example` to `.env`.
2. Set a local PostgreSQL `DATABASE_URL`.
3. Install dependencies: `npm install`.
4. Generate Prisma client: `npm run prisma:generate`.
5. Apply the checked-in baseline and messaging migrations: `npm run prisma:migrate:deploy`.
6. Start API: `npm run start:dev`.

The API listens on port 3000 by default. Health endpoint: `GET /api/v1/health`. Database readiness endpoint: `GET /api/v1/health/ready`.

## Security baseline
- Helmet security headers.
- Explicit CORS origin allowlist.
- Global DTO validation with unknown-property rejection.
- PostgreSQL connection managed by Prisma.
- OTP values and refresh tokens are represented as hashes in the data model; delivery and authentication flows are not implemented yet.
- Never commit `.env`, credentials, signing keys or real OTP values.

## Current scope
The API includes authentication, protected profile/faith/preferences and discovery/matching modules, plus persistent one-to-one messaging over REST and Socket.IO. Messaging requires an active, verified account and an existing mutual match; either member blocking the other disables conversation access. The baseline migration creates the account/profile/matching tables, followed by the messaging migration. No AI packages or AI services are used.

## Messaging
- `GET /api/v1/conversations`
- `POST /api/v1/conversations/from-match/:matchId`
- `GET /api/v1/conversations/:conversationId/messages`
- `POST /api/v1/conversations/:conversationId/messages`
- `PATCH /api/v1/conversations/:conversationId/read`
- Socket.IO namespace: `/messaging`; authenticate with `handshake.auth.token`.
- See `../docs/api/messaging.md` for events, authorization rules and remaining production hardening.
