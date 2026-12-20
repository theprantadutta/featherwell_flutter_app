# Store setup: in-app products

The app sells five non-consumable, one-time products. Use the same product ID in Google Play Console and App Store Connect; the code (`lib/data/purchases/products.dart`) depends on these exact IDs.

| Product ID | Name | Price (US) | What it grants |
|---|---|---|---|
| `remove_ads` | Remove Ads | $1.99 | No video between levels (the bonus-feather card). Videos the player chooses stay. |
| `pack_knits` | Cozy Knits | $0.99 | 5 knit patterns for beanies and scarves |
| `pack_blooms` | Spring Blooms | $0.99 | 5 patterns for flower crowns and bows |
| `pack_party` | Party Time | $0.99 | 5 patterns for party hats and sun hats |
| `supporter_bundle` | Supporter Bundle | $2.99 | All four above; Restore restores all four |

Descriptions (store text, 50 to 80 characters; Play wants at least 50 to promote a product):
- Remove Ads: "No more videos between levels. Optional videos for rewards stay available."
- Cozy Knits: "Five knit patterns for your birds' beanies and scarves."
- Spring Blooms: "Five spring patterns for your birds' flower crowns and bows."
- Party Time: "Five party patterns for your birds' party hats and sun hats."
- Supporter Bundle: "Remove Ads plus all three outfit packs. Thank you for supporting Featherwell!"

Regional prices (the store converts the USD figure, adds tax and rounds):

| Product | US and the rest | 40% group | 60% group |
|---|---|---|---|
| Outfit packs | $0.99 | $0.39 | $0.59 |
| Remove Ads | $1.99 | $0.79 | $1.19 |
| Supporter Bundle | $2.99 | $1.19 | $1.79 |

- 40% group (14): India, Bangladesh, Pakistan, Egypt, Indonesia, Philippines, Vietnam, Nigeria, Kenya, Sri Lanka, Nepal, Algeria, Morocco, Ghana.
- 60% group (12): Brazil, Mexico, Türkiye, South Africa, Colombia, Argentina, Chile, Peru, Malaysia, Thailand, Ukraine, Kazakhstan.

## Google Play Console
**Done 2026-12-20:** all five products exist with the prices above, each with one purchase option `buy` (type Buy, digital content, 174 countries). App Store Connect still needs the regional prices.

1. Upload a build that includes billing (any internal-testing build from now on) so the product pages unlock.
2. Monetize > Products > In-app products > Create product, once per row above: product ID, name, description, default price in USD, then "Set prices" to fill every country from the US price (regional pricing). Activate each one.
3. Setup > License testing: add the testers' Google accounts. Their purchases are free test purchases; pick "Test instrument, always approves" to buy, "slow" or "declines" to test pending and failure.
4. Testers must install from the Play Store listing of a testing track (internal is fine). A sideloaded build can't see products.
5. Real-time developer notifications (Pub/Sub to `POST purchases/webhook/google-play`) come with the backend in Phase 11.

## App Store Connect
1. Agreements, Tax, and Banking: the Paid Apps agreement must be active, or products never load.
2. Featherwell > Monetization > In-App Purchases > "+", type **Non-Consumable**, once per row above: reference name, product ID, price (tier for $1.99 / $0.99 / $2.99, all territories), display name and description, and a review screenshot (the Store screen).
3. Submit the products with the next app version (the first ones must ship with a build).
4. Users and Access > Sandbox > Test Accounts: add sandbox Apple IDs. On a device, sign in under Settings > App Store > Sandbox Account and buy from a debug or TestFlight build.
5. App Store Server Notifications V2 (to `POST purchases/webhook/app-store`) come with the backend in Phase 11.

## How the app handles purchases
- Flow: verify → deliver → finish. Until the backend exists, every receipt is delivered and queued in the sync outbox (`kind = purchase`) for `POST purchases/verify`.
- A pending purchase (cash, carrier billing, approval) unlocks nothing until the payment clears; the app checks again every time it returns to the foreground.
- A receipt the backend rejects unlocks nothing; on Android it stays unacknowledged so Play refunds it within three days.
- Restore (Store and Settings) re-grants everything the store account owns; Delete my data clears purchases on the device, and Restore brings them back.
- Analytics: `store_viewed`, `purchase_start`, `purchase_complete` (product_id, price, currency), `purchase_failed` (reason), `purchase_restored` (count). Firebase also logs `in_app_purchase` on its own.
