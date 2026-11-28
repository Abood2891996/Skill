# TEST_RESULTS — Halcyon v0.1

Run with `bash tests/check.sh` on 2026-11-28 in a Linux cloud container.

| Check | Tool | Result |
|---|---|---|
| Lint | Selene 0.31.0 (minimal Roblox std) | **0 errors, 0 warnings** (it caught 2 real argument bugs during development, both fixed) |
| Compile | Official Luau compiler (mlua vendored) over all 67 source files | **67 compiled, 0 errors** |
| Unit + content + world smoke | 67 tests on the official Luau VM | **67 passed, 0 failed** |
| Place build | Rojo 7.7.1 | **Built `build/Halcyon.rbxl`** |

## What the 67 tests cover
- **Util (6):** signals, reconcile, rate limiter, network schemas (NaN, ∞, overflow, extra args, bad ids), formatting, deterministic RNG.
- **Progression (3), Wallet (3):** level thresholds and caps; refusal of negative, fractional, NaN and oversized grants; earned vs bought tracking.
- **QuestEngine (6):** full multi-quest chain, counts and caps, stat objectives, district de-dup, choices and flags, flag rewards, earn accumulation, job lists, and **no sparse arrays in saved state**.
- **Quest content (4):** every NPC, location, job, vehicle, district, stat and title referenced by the 36 quests exists; dialogue keys match talk stages; the story is one unbroken chain ch1 → ch5.
- **JobEngine (6):** task generation, far-arrival and **teleport rejection**, server-timed holds with repeats, sequence order and mistakes, payout bonuses, co-op cap, expiry.
- **SessionStore (8):** new profiles, migration, **lock blocks a second server**, clean handover, **stale-lock takeover + old server stops writing**, transient failure retries, double transform runs, receipts confirmed only after a write.
- **ReceiptProcessor (6):** grant once, **no "granted" when the save fails and no double grant on retry**, player not loaded, failed grants not recorded, separate purchases, released profiles.
- **Economy/fairness (10):** no Robux car beats cash cars, the top home is cash-earnable, every paid item has a price and summary, the Estate pacing is 40–150 h, prosperity, net worth excludes pass items, stamps never reset, rotation is deterministic.
- **Config (3):** world references, stamp rewards, free starter items.
- **World smoke (12):** the real CityBuilder builds the whole city (3,686 parts, 142 lights) with every location finite and inside its district, no shared blocks, addresses in every district, every quest prop, every property door, screens, boat pads and café stations; every vehicle builds with correct seats, motors, steering and ground clearance; every home × theme interior builds with an exit and a spawn inside.

## Not tested here (requires Roblox Studio)
Physics and driving feel, rendering and lighting, real DataStore/Marketplace/Analytics
calls, replication and multiplayer, streaming, mobile performance, UI layout on devices,
NPC pathing. The engine mock (`tests/mock/Roblox.luau`) checks geometry code for runtime
errors only. It is not a Roblox emulator. Use the checklist in `docs/RUNBOOK.md` §D.
