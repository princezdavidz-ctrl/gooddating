# Settings and account management

The Settings screen groups privacy/discovery, notifications, account security, app preferences and account actions.

## Included prototype controls
- Profile visibility and discovery pause switches.
- Online status and read-receipt switches.
- Notification preferences entry point.
- Change-password form with required-field, minimum-length and confirmation validation.
- Blocked-members empty state and local unblock list structure.
- Dark appearance preference placeholder and language display.
- Sign-out confirmation.
- Permanent account-deletion warning and confirmation.

## Production requirements
All values currently live only in widget state. The backend must persist preferences, enforce visibility and discovery controls, securely change passwords, revoke sessions on sign-out, and implement a verified account-deletion workflow with retention/legal safeguards. Block and unblock actions must be server-enforced and must also prevent contact, discovery and messaging as specified by the safety policy. Notification preferences should open the canonical notification settings screen when navigation is consolidated.

No account operation is executed by this prototype. Password changes, sign-out, deletion, preference sync and blocked-member retrieval are not connected to a service.
