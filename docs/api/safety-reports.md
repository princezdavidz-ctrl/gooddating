# Safety reports API

All routes require an authenticated access token. The reporter identity is derived from the token; clients cannot submit reports on behalf of another account.

## Submit a report

`POST /api/v1/safety/reports`

Request body:

```json
{
  "reportedUserId": "UUID",
  "reason": "HARASSMENT",
  "details": "Optional details, maximum 1000 characters"
}
```

Allowed reasons: `HARASSMENT`, `SCAM`, `FAKE_PROFILE`, `INAPPROPRIATE_CONTENT`, `OTHER`.

The API rejects self-reporting, inactive/unverified reporters and unknown/deleted targets. Reports are persisted with status `OPEN`.

## View submitted reports

`GET /api/v1/safety/reports/mine`

Returns the authenticated member's submitted reports and their current moderation status.

## Moderation boundary

The current API supports report submission and member report history. An administrator-only moderation queue, reviewer assignment, status transitions, evidence retention, escalation and appeal workflow are still required before launch. Reports must be handled confidentially and must not be exposed to the reported member.
