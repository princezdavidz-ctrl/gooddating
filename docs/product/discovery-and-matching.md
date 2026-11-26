# Covenant discovery and profile experience

## Member profile model
The mobile discovery feature accepts verified member profile records containing:
- Stable member ID, first name and adult age.
- City and Christian denomination.
- Member-written biography.
- Faith values and church attendance.
- Optional education and profile photo URL.

The UI does not generate or invent member records. The default screen shows an empty state until the backend supplies eligible profiles.

## Discovery interactions
- Age and denomination filters are applied to the profiles supplied to the screen.
- A member can open a full profile, like it, or pass.
- Like/pass decisions are currently held in local screen state only.
- Profile photos are loaded from the supplied photo URL; a placeholder appears when no URL is supplied.

## Matching rules
The deterministic rules helper defines a match only when both members have liked each other. It rejects self-matches. Faith overlap is a Jaccard similarity calculation over explicitly selected faith values; it is a descriptive helper and is not presented as an AI score or a final compatibility verdict.

## Production integration still required
The discovery API must return only eligible, verified, active adult profiles and enforce block/report exclusions, privacy settings, preference filters, pagination and rate limits server-side. Likes, passes and mutual matches must be persisted transactionally on the backend. The server must be authoritative for mutual-match creation and notifications. Local UI actions are prototypes and do not create real matches.
