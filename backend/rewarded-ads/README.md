# Mittai Crush — server-side rewarded bundle (staged, not deployed)
The debug Android APK uses Google's sample rewarded unit and native SDK earned events.
This backend is intentionally not exposed or enabled until a dedicated Firebase project,
production ad unit, persistent authenticated guest accounts, and trusted cloud wins exist.
Do not use the test client's local coin balance as a production wallet.

## Live flow
1. A trusted game service grants the star-based 50/75/100 base coins in a Firestore transaction and writes
   `players/{uid}/wins/{winId}` with `eligible: true, stars: 1|2|3, baseCoins: 50|75|100, bonusGranted: false`, matching the trusted star rating.
   Never expose a client-writeable win receipt.
2. The authenticated client calls `startVictoryAdBundle({winId})`. The returned opaque
   session is specific to that player and win; set the SDK SSV user ID to the Firebase UID
   and custom data to `sessionId.step` for each of the three ad impressions. The native bridge
   accepts these as parameters. The current debug client deliberately sends no live session.
3. The native SDK can show the next ad following dismissal of an earned ad from this
   explicitly opted-in bundle. Skip, cancel or unavailable ads interrupt the sequence.
4. Configure the live AdMob reward unit to issue 1 `ad_credit` per earned impression. Enable
   SSV using the HTTPS URL of `admobRewardCallback`. Set the function's
   `ADMOB_REWARDED_UNIT_NUMERIC_ID` to the unit's numeric suffix; no test ID allowed.
5. The callback verifies Google's ECDSA signature, checks unit, UID, session, step and
   timestamp against server records, and atomically deduplicates the global transaction ID.
   Only three distinct verified steps earn exactly the server-confirmed base amount again. Delayed callbacks can arrive
   out of order. No client callback changes the live server wallet.
6. Poll/call `getVictoryAdBundle({sessionId})` as the same authenticated user to obtain the
   server-confirmed progress and balance. A production client must display pending until
   confirmed, and restore pending sessions after restart. Keep the real ad unit disabled
   until the client uses these server endpoints and server-owned coin and win records.
7. Existing Firestore rules deny client writes to players and deny other paths by default.
   Do not loosen them. Add authentication persistence, App Check/rate limits, telemetry,
   production consent controls and a signed SSV end-to-end test before enabling real ads.

`npm test` or `node --test ssv.test.mjs` verifies cryptography using generated keys and
settlement invariants; test fixtures are not Google revenue events. Deploy only after the
project/database/AdMob configuration and billing have been confirmed.
