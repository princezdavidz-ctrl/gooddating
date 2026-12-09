# Profiles, Faith, Preferences and Safety API

All endpoints require `Authorization: Bearer <access-token>`. The account ID is derived from the verified token; clients cannot select another account's profile.

## Profile
- `GET /api/v1/profile/me` — account summary, profile, faith, preferences, settings and completion status.
- `PUT /api/v1/profile/me` — replace editable profile fields: `fullName`, `gender`, `city`; optional `countryCode` (ISO alpha-2, defaults to KE) and `bio` (maximum 500 characters).

## Faith
- `GET /api/v1/profile/me/faith`
- `PUT /api/v1/profile/me/faith` — `denomination`, optional `churchAttendance`, and optional `faithValues` array.

## Partner preferences
- `GET /api/v1/profile/me/preferences`
- `PUT /api/v1/profile/me/preferences` — age range (18–80), location scope, maximum distance in kilometres, long-distance setting, education preference, denomination and faith-value arrays, relationship intent, marriage timeline and church importance. Partial updates are supported.

## Privacy settings
- `GET /api/v1/profile/me/settings`
- `PUT /api/v1/profile/me/settings` — visibility, online status, read receipts and notification preferences.

## Blocked members
- `GET /api/v1/profile/me/blocks`
- `POST /api/v1/profile/me/blocks` with `blockedUserId` UUID and optional `reason`.
- `DELETE /api/v1/profile/me/blocks/:blockedUserId`

Self-blocking, unknown/deleted targets and duplicate blocks are rejected. Unblocking removes only the authenticated user's block record.

## Outstanding
Profile photo upload and private media storage require a configured storage provider and signed-upload flow. These endpoints do not expose photo URLs. Profile/faith/preference data is stored in PostgreSQL through Prisma; production database configuration and migrations still need deployment verification. Server-side discovery exclusion and messaging enforcement must consume the block list in their respective milestones.
