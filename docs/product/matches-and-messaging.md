# Matches and messaging

## Milestone 6 UI
- Matches list is driven by supplied mutual-match records; default state is empty.
- Match detail confirms the mutual connection and sets expectations for a respectful first conversation.
- Conversation list and one-to-one chat are driven by supplied conversation/message models.
- Message model includes local timestamp, sender direction and sending/sent/delivered/read status.
- Chat composer adds messages to local in-memory state only.
- Attachment affordance explains that secure upload is not yet connected.
- Chat safety menu provides block and report flows with reason selection.

## Not connected
No server-side mutual-match creation, message delivery, persistence, WebSockets, push notifications, media upload, moderation, or enforcement of blocks/reports. UI status labels are model fields and must be populated by the backend; local sends remain marked as local prototype behavior.

## Security requirements before launch
Enforce mutual-match authorization on every conversation endpoint; verify participant identity server-side; persist messages with access controls; rate-limit sends; scan uploaded media; retain auditable report records; enforce blocks in discovery, matching and messaging; provide user deletion and data-retention workflows.
