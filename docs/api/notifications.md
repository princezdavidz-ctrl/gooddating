# Notifications API

All endpoints require an authenticated access token.

## List notifications

`GET /api/v1/notifications?limit=50`

Returns the authenticated member's newest notifications and unread count. The limit is clamped to 1–100.

## Mark one notification read

`PATCH /api/v1/notifications/:notificationId/read`

Only the owner can mark a notification read. Unknown or other-member notification IDs return not found.

## Mark all notifications read

`PATCH /api/v1/notifications/read-all`

Marks every unread notification owned by the authenticated member as read.

## Current notification triggers

- A mutual match creates a MATCH notification for both members.
- A new message creates a MESSAGE notification for its recipient.
- Per-account match/message notification preferences are respected.
- Notifications are persisted in PostgreSQL.

Push delivery and device-token registration are not yet implemented. The current inbox is in-app only. A production push provider, device token lifecycle, delivery receipts, retry policy and quiet-hours scheduling remain.
