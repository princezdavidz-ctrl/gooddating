# Covenant onboarding flow

## Current mobile UI milestone

1. Splash and welcome.
2. Introductory onboarding slides.
3. Sign in or create account.
4. OTP screen (prototype navigation only; no OTP provider is connected).
5. Adult eligibility: collect date of birth and prevent progression for users under 18.
6. Personal profile: full name, gender, city/town, and short biography.
7. Christian identity: denomination, church attendance frequency, and selectable faith values.
8. Profile photo guidance screen (media picker and secure storage are not connected yet).

## Data and security requirements before production

- Persist date of birth securely for eligibility enforcement; never display it on the public profile.
- Enforce the minimum age of 18 on the server as well as the client.
- Add rate-limited email/phone OTP issuance and verification, expiry, attempt limits, and abuse monitoring.
- Validate and normalize all profile fields on the server.
- Implement consent, privacy controls, account deletion, blocking, reporting, and moderation.
- Use private object storage with signed upload/download URLs for profile media.
- Obtain explicit consent before processing or displaying profile information.

The current screens are a UI implementation milestone. Form state is not persisted, authentication is not live, and photo upload is not functional yet.
