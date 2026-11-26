# Covenant partner preferences

The mobile onboarding preference step currently collects:

- Preferred age range (18–80).
- Preferred location scope and distance radius.
- Whether long-distance relationships are acceptable.
- One or more Christian denominations, with an inclusive "Any Christian denomination" option.
- Shared faith values.
- Relationship intention focused on marriage or a serious relationship leading to marriage.
- Desired marriage timeline.
- Education preference.
- Importance of church and community life.

## Matching policy

Preferences are inputs to deterministic discovery and compatibility rules. Mutual likes are required to create a match. The app does not use AI, automated personality inference, or AI-generated compatibility scores.

## Current implementation boundary

Selections are held in screen state only. They are not saved to an account or used to rank real profiles yet. Backend persistence, server-side validation, discover filtering, and matching rules will be implemented in later milestones. Location scope is currently a preference selection, not GPS collection or background location tracking.
