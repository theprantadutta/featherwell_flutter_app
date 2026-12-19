# Monetization and retention rules

Featherwell's current decisions. Implementation details live in CLAUDE.md (Monetization, Notifications) and `docs/store-setup.md`.

## Ads (google_mobile_ads)

Two formats only until the game has players: rewarded and rewarded interstitial. No banners, plain interstitials or app open ads; no mediation adapters.

| Format | Placement | Rules |
|---|---|---|
| Rewarded (player-chosen) | Hint past the free allowance, extra branch, double feathers on level complete, free feathers on Home (+20, 30 min), outfit trial (2 videos, 24 h), Daily Song streak saver, skip a level after 3 restarts | Keep one preloaded; a tap waits up to 4 s for a fill; grant the reward exactly once; no fill keeps the hint (up to 3/day) and extra branch free |
| Rewarded interstitial | After a level or Daily Song, behind our own 5 s intro card (+10 feathers) | From level 10, every 2nd completion, 90 s apart, never after a restart or a trip to the background, never in the first session's first 5 levels; Remove Ads turns off only this |

- The amounts, waits and caps above are defaults; the dashboard's Game tuning page can change them without a release.
- Tap guards: level-complete buttons 900 ms, intro card 500 ms, a 0.7 s curtain before the video, so a tap meant for something else never lands on an ad.
- Startup preloads are staggered 1.5 s apart; failed loads back off 15 s → 5 min.
- UMP consent at startup, failing closed (no ads on error), 10 s timeout, retried when the network returns, never mid-level; ATT via UMP on iOS. Settings shows "Privacy choices" when UMP requires it.
- Diagnostics: `ad_load_stats` (per format requests, fills, failures, error codes; sent on background), `rewarded_offer` and `level_end_ad` with an `outcome` for every decision, `ad_revenue` (paid event).

## In-app purchases

- Products: `remove_ads` $1.99, `pack_knits` / `pack_blooms` / `pack_party` $0.99, `supporter_bundle` $2.99 (all four). No subscription in v1.
- Flow: verify with the backend → deliver → finish. A rejected receipt delivers nothing and stays unacknowledged on Android; "can't verify now" delivers and requeues; pending payments never deliver until they clear (reconciled on every resume and after sign-in).
- iOS `appAccountToken` must be a UUID. Compare product IDs, never display names.

## Retention

- Play first: a new install goes straight into level 1; keep every gate out of the first session.
- More levels on day 0 means more players come back: keep the next level one tap away.
- Finalize a level's rewards and stats when the app goes to the background on the level-complete card.
- Reminders: local first (the day-1 reminder needs no account), at most 3 a week, fading the longer a player is away; the server skips accounts under 48 h old. Never a `route` key in push data.
- Notification permission: a soft ask after a good moment (first 3★ at level 5+, or the first Daily Song), never at launch.
- Every reward collects itself or is one tap away.
- Event names are checked against Firebase's reserved list; every param needs a GA4 custom definition (`docs/analytics.md`).
