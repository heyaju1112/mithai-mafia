# Mittai Crush

Android-first original match-3 game for India. Working name pending trademark clearance. Original art and audio only.

## Requirements
- Email/password and Google account authentication; cloud progress; immutable player ID; unique editable username and profile picture.
- Three lives maximum; regenerate one every 30 minutes; two verified rewarded ads restore one life. Proposed: deduct one life on failure, not success. Server-authoritative reward ledger and timestamps; idempotent ad claims.
- Daily spin with in-game rewards only; proposed one free spin daily and optional rewarded spins.
- 1,000 data-driven levels, tested for solvability and difficulty; first milestone 20 playable levels.
- Match-four line blast, area bomb, colour clear, hammer, shuffle and extra moves.
- Localizable UI, English initially, then Hindi, Tamil, Telugu, Malayalam, Kannada, Bengali and Marathi.
- Proposed Firebase Auth, Firestore, Storage, server functions; AdMob test ads before live ads; Google Play Billing for optional digital purchases.
- Preserve original main branch; use mittai-crush development branch.

## Acceptance gates
Playable Android build, touch input, match/cascade validation, no-move recovery, tested level goals, life persistence, verified reward callbacks, account deletion and profile security. No release until device testing and name clearance.
