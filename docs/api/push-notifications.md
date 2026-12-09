# Push notification device tokens

Covenant currently stores Android Firebase Cloud Messaging (FCM) device tokens. This is the registration foundation only; it does not send push messages until Firebase Admin credentials and a delivery provider are configured.

All routes require a valid access token.

## Register or refresh a device token

`POST /api/v1/notifications/device-tokens`

```json
{ "token": "<FCM registration token>" }
```

The token is unique across accounts. Registering a token again refreshes its last-seen timestamp and associates it with the authenticated account. The API stores Android tokens only.

## Unregister a device token

`DELETE /api/v1/notifications/device-tokens`

```json
{ "token": "<FCM registration token>" }
```

Unregistration disables the token for the authenticated account. It does not expose or modify another account's token.

## Delivery status and prerequisites

- In-app notification records and preferences are already persisted by the API.
- Device tokens are now persisted and can be disabled on logout or token refresh.
- Actual FCM delivery is not enabled yet.
- Before enabling delivery, configure a Firebase project, Android `google-services.json`, Firebase Admin service credentials in the backend secret store, and a delivery worker/provider.
- Never commit Firebase service-account JSON or private keys to the repository.
- The Android app still needs Firebase Messaging initialization, permission handling, token refresh listeners and notification tap routing before it can register real device tokens.
