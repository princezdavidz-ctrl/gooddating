# Discovery and Matching API

All endpoints require an access token. The viewer identity is always taken from the verified token.

## Endpoints
- `GET /api/v1/discovery?limit=20&offset=0` — returns eligible member profiles with bounded pagination (limit 1–50).
- `POST /api/v1/discovery/swipes` — body: `{ "targetUserId": "<uuid>", "action": "LIKE" }` or `"PASS"`.
- `GET /api/v1/matches` — lists mutual matches for the authenticated account.

## Eligibility and safety
- Only active, email- or phone-verified adults with completed personal and faith profiles and VISIBLE settings are discoverable.
- Both members' age ranges, denomination selections, faith-value preferences and relationship intent are checked.
- Members are excluded if either party has blocked the other, or if the viewer has already swiped on them.
- Self-swipes are rejected. Repeated swipes update the existing unique actor/target record.
- A match is created only after reciprocal LIKE records exist. Match member IDs are stored in canonical sorted order, with a database unique constraint preventing duplicate pairs.

## Deployment notes
The Prisma schema now includes `Swipe` and `Match` models. Before running the API against PostgreSQL, generate the Prisma client and create/apply a migration. The code does not create a database migration automatically. Profile photo/media delivery, gender preferences, geographic distance calculations, moderation/report review, and real-time match notifications remain future work.


Location scope enforcement currently supports same-city and same-country preferences. Maximum-distance radius and education preferences are stored but are not used as discovery filters yet; distance enforcement requires member coordinates and education requires a member education field.
