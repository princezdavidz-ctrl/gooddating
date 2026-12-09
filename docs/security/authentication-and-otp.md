# Authentication and OTP API

## Endpoints
- `POST /api/v1/auth/register`: create an adult account and send an email verification code.
- `POST /api/v1/auth/login`: validate email/password and send a second-factor email code.
- `POST /api/v1/auth/verify-otp`: consume a one-time code and issue access/refresh tokens.
- `POST /api/v1/auth/resend-otp`: invalidate the previous challenge and send a fresh code subject to a cooldown.
- `POST /api/v1/auth/password-reset/request`: request a reset code without revealing whether an email belongs to an account.
- `POST /api/v1/auth/password-reset/confirm`: verify a purpose-bound code, update the password and revoke existing refresh sessions.
- `POST /api/v1/auth/refresh`: rotate a single-use refresh token.
- `POST /api/v1/auth/logout`: revoke the supplied refresh session; requires a valid access token.
- `GET /api/v1/auth/me`: return the authenticated account; requires a valid access token.

## Registration request
```json
{
  "email": "member@example.com",
  "password": "a-long-unique-password",
  "dateOfBirth": "1994-06-15",
  "termsAccepted": true,
  "privacyAccepted": true
}
```

## OTP resend request
```json
{
  "challengeId": "00000000-0000-4000-8000-000000000001"
}
```

OTP verification request
```json
{
  "challengeId": "00000000-0000-4000-8000-000000000001",
  "code": "123456"
}
```

## Security controls in this milestone
- Registration rejects users younger than 18.
- Registration requires explicit Terms and Privacy acceptance and records both acceptance timestamps and document versions.
- Passwords are hashed with bcrypt (12 rounds).
- OTPs are cryptographically random six-digit values, bcrypt-hashed at rest, purpose-bound (verification, login or password reset), expire, and have configurable attempt limits and resend cooldown.
- Password reset uses a generic response to prevent account enumeration and revokes existing refresh sessions.
- OTP delivery uses SMTP; the service does not return or log OTP values.
- Login requires password validation followed by email OTP.
- Access JWTs and refresh JWTs use separate secrets.
- Refresh tokens are stored as SHA-256 hashes and rotated with a conditional single-use revocation.
- Protected endpoints validate access-token type and signature.
- Global DTO validation rejects unknown request properties.

## Required environment
Set `JWT_ACCESS_SECRET` and `JWT_REFRESH_SECRET` to different, high-entropy secrets of at least 32 characters. Configure SMTP_HOST, SMTP_PORT, SMTP_SECURE, SMTP_USER, SMTP_PASSWORD and SMTP_FROM. Never commit real secrets.

## Operational caveats
Email OTP delivery requires working SMTP credentials. Phone/SMS OTP is not implemented. Add distributed rate limiting, abuse monitoring, account recovery, email-change verification, device/session management, security audit logging and penetration testing before production. Authentication has not been run against a live PostgreSQL instance in this repository change.
