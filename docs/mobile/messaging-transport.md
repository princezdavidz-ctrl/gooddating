# Flutter messaging transport foundation

The mobile client now has a secure session-token store and transport clients for the persistent messaging API.

## Components

- `CovenantSessionStore` stores the access token with `flutter_secure_storage`; it does not place tokens in ordinary preferences.
- `MessagingApiClient` sends bearer-authenticated REST requests for conversations, paginated message history, message creation and read acknowledgements.
- `MessagingSocketClient` connects to the Socket.IO `/messaging` namespace using the same access token in the handshake and exposes conversation join, send, delivered and read events.

## Configuration

Construct the API client with the backend origin, for example:

```dart
final sessionStore = CovenantSessionStore();
final api = MessagingApiClient(
  baseUrl: const String.fromEnvironment('COVENANT_API_BASE_URL'),
  sessionStore: sessionStore,
);
final socket = MessagingSocketClient(
  baseUrl: const String.fromEnvironment('COVENANT_API_BASE_URL'),
  sessionStore: sessionStore,
);
```

Set `COVENANT_API_BASE_URL` at build time to the HTTPS origin of the deployed Covenant API. Do not include `/api/v1`; the client adds that prefix. Local development may use an HTTP localhost origin with the appropriate Android emulator host mapping.

## Current integration boundary

The sign-in, registration and OTP Flutter screens are still presentation prototypes and do not yet save a backend-issued access token. Therefore these transport clients are not yet wired into the conversation/chat widgets, and the app cannot yet exchange live messages. Do not insert a manually generated or hard-coded token. The next client milestone must connect the real authentication response to `CovenantSessionStore`, then bind the conversations and chat screens to these clients.

The backend remains authoritative for sender identity, match eligibility, block checks, message persistence and read-receipt privacy. The mobile client must never submit a sender ID.

No AI SDK, AI API, model or AI-based message processing is used.
