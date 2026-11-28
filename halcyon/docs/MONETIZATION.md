# MONETIZATION — Halcyon

## Principles (enforced in code or tests)
1. **Free players can do everything that matters:** the whole story, all jobs, every
   district, events, the top earnable home (Ashgrove Estate) and the fastest car (Vale Aurora).
2. **No pay-to-win:** no Robux vehicle is faster or stronger than the best cash car (test:
   `Economy.spec` "no Robux vehicle is faster..."). The only gameplay boost is VIP's +10%
   job pay. That is small, capped, and has no effect on competitive leaderboards because
   they rank earned cash.
3. **Transparent:** the exact Robux price and contents are shown in our confirm sheet
   *before* Roblox's own prompt. There is no premium currency and no random paid rewards.
4. **No pressure:** no countdowns, no "limited stock", no streak loss; cash bundles are
   capped at 5 per day and disappear from the store once the cap is reached.
5. **Status stays honest:** Robux items count as $0 net worth; bought cash never counts as
   "earned" or as reputation.
6. **Safe:** receipts are idempotent and only confirmed after saving (see ARCHITECTURE.md).

## Catalogue

| Type | Item | R$ | What the player gets |
|---|---|---|---|
| Pass | Halcyon VIP | 399 | Velvet Lounge, gold nameplate, +4 garage slots, +10% job pay, VIP title |
| Pass | Signature Garage | 549 | Lumen GT + Coral Cruiser (style cars, capped speed), +6 garage slots, home showroom |
| Pass | Skyline Penthouse Key | 799 | Penthouse at the top of the Spire: sky pool, DJ booth, private elevator |
| Pass | Coral Seaside Villa | 699 | Private cove villa with infinity pool and dock |
| Pass | Party Host Kit | 249 | 2× Open House guests, fireworks button and party lights at home, title |
| Pass | Custom Plates | 99 | Filtered custom plate text on every car |
| Product | Pocket Money / Payday / Windfall | 49 / 199 / 699 | +$8k / +$40k / +$160k (max 5 per day) |
| Product | Sky Show | 99 | 2-minute server-wide fireworks with your name in the news |
| Product | Billboard Shout-out | 39 | Your filtered message on city boards for 10 min, labelled "paid message" |
| Subscription | Halcyon Insider | (set on dashboard) | An exclusive neon paint every month (12 different, kept forever), Insider title and trail, +$1,500 per daily stamp, Velvet Lounge access |

Prices are starting points. Use Roblox's price optimization tools after launch.

## Other revenue (no code needed)
- **Premium Payouts:** automatic, based on how long Premium members play. Halcyon thanks
  Premium players with +$500 per daily stamp. This is cosmetic-level value only.
- **Paid private servers:** enable in Game Settings for friend groups and roleplay crews.
- **Official Roblox ads:** frames tagged `SponsorSlot` (Courier Hub, Boardwalk, Arcade) are
  reserved for Roblox's official ad units, if your experience is eligible. City boards
  show **only** city info and clearly labelled player shout-outs, never fake ads.

## Analytics (already logged)
Economy sources/sinks by transaction type (Gameplay, Shop, IAP, TimedReward), passes
purchased, products granted, level-ups, quest completions and the onboarding funnel. Look
at conversion and where new players drop off, and fix friction. Don't tune for pressure.
