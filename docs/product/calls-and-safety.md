# Calls and communication safety milestone

## UI delivered
- Call history model and list (empty by default).
- Call setup screen with microphone/camera permission-state placeholders.
- Call launch dialog clarifies calling service is not implemented.
- Safety Centre advice covering privacy, meeting, calls, block/report, consent and emergencies.

## Not implemented
- Real voice/video transport, incoming call notifications, device permission APIs, call signaling, call recording, encrypted media, backend history, or reporting/block enforcement.

## Required before release
Use a vetted calling provider or WebRTC implementation; obtain permissions only in context; enforce matched-member authorization server-side; secure signaling and media transport; never enable call recording by default; add abuse reporting, call termination controls, and consent handling; verify privacy and emergency guidance by jurisdiction.
