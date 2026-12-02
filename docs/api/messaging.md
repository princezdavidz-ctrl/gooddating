# Messaging API

All REST endpoints require an access token in the Authorization bearer header. The authenticated account ID is always taken from the verified token; clients cannot send as another member.

## REST endpoints
- `GET /api/v1/conversations` — list conversations belonging to the signed-in member, with the latest message preview.
- `POST /api/v1/conversations/from-match/:matchId` — open or create the one-to-one conversation for an existing mutual match.
- `GET /api/v1/conversations/:conversationId/messages?limit=50&before=<ISO timestamp>` — retrieve messages, newest first in the database and returned in chronological order; limit is bounded to 1–100.
- `POST /api/v1/conversations/:conversationId/messages` — persist a text message. Body: `{ "body": "..." }`; 1–2000 characters.
- `PATCH /api/v1/conversations/:conversationId/read` — mark messages from the other member as read.

## Socket.IO
Connect to the `/messaging` namespace using the access token in the Socket.IO handshake auth object: `{ "token": "<access-token>" }`.

Client events:
- `conversation:join` with `{ "conversationId": "<uuid>" }`
- `message:send` with `{ "conversationId": "<uuid>", "body": "..." }`
- `message:delivered` with `{ "conversationId": "<uuid>" }`
- `message:read` with `{ "conversationId": "<uuid>" }`

Server events:
- `conversation:joined`
- `message:accepted`
- `message:new`
- `message:delivered`
- `message:read`

## Authorization and safety
- A conversation is created only from an existing mutual match.
- Only the two matched members can open or read that conversation.
- Both accounts must remain active; a verified email or phone is required.
- A block by either member disables access to the conversation.
- Message sender identity is derived from the access token/socket handshake.
- Message bodies are trimmed, non-empty and limited to 2,000 characters.
- Messages are stored in PostgreSQL; delivery and private seen timestamps are persisted.
- The sender-visible read receipt timestamp respects the recipient's `readReceipts` privacy setting; private seen state is retained for unread tracking.

## Production requirements still outstanding
- Configure and run the Prisma migration against the target database.
- Add distributed rate limiting, abuse/spam detection and moderation/report workflows.
- Add push notifications, attachment storage/scanning, message retention and account-deletion handling.
- Configure Socket.IO origin allowlisting and a shared adapter for multi-instance deployments.
- Use TLS end-to-end and review logging/retention so message bodies are not written to application logs.
- Add integration tests against PostgreSQL and authenticated Socket.IO clients.

No AI service, model, SDK, or AI-based message processing is used.
