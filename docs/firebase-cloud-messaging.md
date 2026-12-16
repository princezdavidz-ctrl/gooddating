# Covenant Firebase Cloud Messaging setup

## Firebase project and Android app

- Firebase project: `covenant-af57a`
- Android application ID: `com.covenant`
- Keep the existing `google-services.json` in `apps/mobile/android/app/`.
- In Google Cloud Console for this Firebase project, ensure the Firebase Cloud Messaging API is enabled.

## Render API secret

1. In Firebase Console, open **Project settings → Service accounts**.
2. Generate a private key for a dedicated service account that is allowed to send Firebase Cloud Messaging messages.
3. In Render, open the `covenant-api` service → **Environment**.
4. Add `FIREBASE_SERVICE_ACCOUNT_JSON` as a **secret** and paste the complete service-account JSON as its value. Alternatively, compact the JSON and base64-encode it locally, then set `FIREBASE_SERVICE_ACCOUNT_JSON_BASE64` instead.
5. Save and redeploy the API.
6. Never commit the service-account JSON/private key, add it to the mobile app, or send it in chat.

The API uses the service account to obtain short-lived OAuth access tokens and calls the Firebase Cloud Messaging HTTP v1 API. The service-account private key is read only by the backend. If the secret is absent, in-app notifications continue to be stored but push delivery is skipped.

## Physical Android device test

1. Pull the latest branch/merge, then run `flutter pub get` in `apps/mobile`.
2. Install and launch the app on a physical Android device with Google Play services. Accept notification permission when Android asks.
3. Sign in and complete OTP verification. The app fetches the FCM registration token and sends it to the authenticated `POST /api/v1/notifications/device-tokens` endpoint. Token refreshes are registered automatically.
4. Sign in as a second Covenant account on another device (or a separate test installation).
5. Put the receiving device in the background. From the other account, create a mutual match or send a message to the receiving account.
6. Confirm an Android notification appears. Tap it and verify the app opens. For foreground testing, keep Covenant open and verify the in-app notification banner appears.
7. Sign out and confirm the device token is disabled by the `DELETE /api/v1/notifications/device-tokens` endpoint.
8. Repeat after reinstalling the app to confirm a refreshed token is registered.

## What is not automated

A real phone, a verified Firebase service-account secret in Render, and two usable test accounts are required to complete the end-to-end device test. Automated backend tests cannot prove that Android displays a notification.
