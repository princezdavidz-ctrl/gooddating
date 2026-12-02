# Calls and communication safety milestone

## UI delivered
- Call history is a typed, data-driven list with an explicit empty state.
- Voice and video call types, call outcomes, timestamps and optional durations are represented.
- Call setup previews microphone and camera preference controls.
- The start-call action clearly reports that calling is not available yet.
- Safety Centre guidance covers personal information, safer meetings and calls, reporting, blocking, privacy, consent and urgent danger.
- Messaging includes prototype block and report dialogs.

## Not connected
Call history is not populated by a calling provider. Microphone and camera switches are local previews and do not request operating-system permissions. Voice/video transport, call authorization, device permissions, reporting submission, moderation workflows and server-enforced blocking are not implemented.

## Required before release
- Permit calls only between mutually matched, unblocked members.
- Obtain runtime microphone/camera permissions at the point of use.
- Use an authenticated calling provider with short-lived room credentials.
- Provide call termination, abuse reporting and auditable safety events.
- Enforce blocks across discovery, matches, messages and calls.
- Review safety and emergency guidance for each launch jurisdiction.
