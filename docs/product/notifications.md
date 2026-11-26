# Notifications

Covenant's mobile prototype provides an inbox for match, message, like, and system notification categories.

- Category filters and read/unread presentation.
- Mark an individual notification read by tapping it.
- Mark all notifications read.
- Session-local category preference switches.
- Dashboard bell opens the inbox.

## Prototype limitations

Notification records and preferences remain in-memory. No persistence, push token registration, FCM/APNs delivery, backend event processing, badge synchronization, quiet-hour scheduling, or deep-link routing is implemented.

## Planned backend integration

1. Persist notification records and preferences.
2. Enforce per-category preferences and quiet hours server-side.
3. Add FCM/APNs token lifecycle and delivery.
4. Trigger notifications from transactional match, message and like events.
5. Deep-link to the relevant match or conversation.
6. Add pagination, delivery telemetry, retry and privacy controls.
