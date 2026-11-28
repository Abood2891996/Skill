# ARCHITECTURE — Halcyon

## Layout (Rojo → Roblox)

```
halcyon/
  default.project.json        Rojo project (StreamingEnabled, Future lighting)
  src/shared  → ReplicatedStorage.Shared     (code both sides can read)
    Config/      all tunable data: economy, districts, vehicles, homes, jobs, products,
                 events, collectibles, cosmetics, sounds, Story/{Quests,Characters}
    Domain/      PURE game logic (no engine APIs, fully unit-tested):
                 QuestEngine, JobEngine, RaceEngine, CrewEngine, TradeEngine, DistrictCup,
                 Season, Wallet, Progression, Prosperity, Standing, Stamps, DailyRotation
    Util/        Signal, Schema (network validation), RateLimiter, Rng, TableUtil, Format
    Net/         client networking helper
  src/server  → ServerScriptService.Server
    init.server.luau          bootstrap: Init all services, then Start (Data last)
    Data/        SessionStore, ReceiptProcessor (pure + tested), Template (save shape)
    Services/    23 services + Telemetry (below)
    World/       CityBuilder, Styles, Landmarks, VehicleFactory, InteriorBuilder, Kit
  src/client  → StarterPlayerScripts.Client
    Controllers/ State, HUD, Phone, Dialogue, Vehicle, WorldFX, Intro, Race, Trade, MapView,
                 PhotoMode, Radio
    UI/          Theme, Components
  tests/         run.luau (runner), specs/, mock/Roblox.luau, compile.luau, check.sh
  tools/luaurun  Rust host for the official Luau VM (test runner)
```

## Services

| Service | Responsibility |
|---|---|
| NetService | The only door from client to server: schema check → rate limit → handler in `pcall`. Malformed calls add strikes (kick at 30). |
| DataService | Load / autosave (60s, also the lock heartbeat) / release via SessionStore. BindToClose waits up to 25s. Falls back to in-memory data in Studio without API access (loudly warned). |
| StateService | Builds the client's read-only view, debounced 4×/s. Toasts. |
| EconomyService | The only code that changes cash, XP, level and reputation. Leaderstats. Analytics. |
| WorldService | Builds the city, lighting/atmosphere, day-night (24 min), night lights, blackout. |
| ZoneService | Server-side position checks every 0.5s → district/location entered (quests, events, HUD). |
| ProsperityService | Live district economy (pay/price multipliers), broadcast every 30s. |
| QuestService | Feeds events into QuestEngine, rewards, daily/weekly rotation, NPC dialogue, choices. |
| JobService | Shifts, task generation, server-detected arrivals, server-timed holds, co-op, payouts. |
| VehicleService | Buy/sell/summon/paint/plates, garage capacity, network ownership, seat locking. |
| PropertyService | Buy, private interiors ("pockets"), themes, Open Houses, likes, host fireworks. |
| MonetizationService | Passes, products (idempotent receipts), subscriptions, server-side prompts, caps. |
| EventService | World events (7 types), weather, Sky Show. |
| NewsService | Headlines, city info boards, labelled paid shout-outs, earned-cash leaderboard. |
| CollectibleService | 30 Lumen Shards, milestones. |
| NPCService | 6 story characters, 18 ambient townsfolk that follow players around the city. |
| SocialService | Nameplates (name/title/class/reputation), titles, trails, daily stamps, Premium thanks. |
| InteractionService | Story props, Spire elevators, Undercity hatch, Velvet Lounge doors, telescope, kiosks. Teleports stream first. |
| RaceService | Race lobbies, countdowns, checkpoint validation (RaceEngine), rewards, records. |
| CupService | Weekly District Cup: buffered points → shared DataStore every 2 min (UpdateAsync), weekly rewards. |
| SeasonService | Current season, decorations, season broadcast. Seasonal quests rotate in QuestService. |
| CrewService | Crews persisted per crew key; every change is a CrewEngine op inside UpdateAsync. |
| TradeService | Vehicle trades (TradeEngine), proximity checks, immediate saves, trade log. |

## Security model (server authority)

- The client **never** sends amounts, positions, prices, rewards or outcomes. It sends
  intents ("start shift courier", "buy vehicle kestrel") that are validated by schema.
- Job arrival is detected **by the server** from the character position; holds are timed
  by server-side ProximityPrompts; travel speed is checked against `MaxTravelSpeed`
  (teleport detection).
- Every cash change goes through `Wallet` (integers only, no NaN/negative, per-grant cap
  `MaxSingleGrant`, global cap `MaxCash`).
- Purchases: the server opens Roblox prompts only after checks; grants run in
  `ProcessReceipt` only; receipts are saved in the same write as the grant.
- Session locking prevents "join two servers and duplicate items".
- Player text (plates, shout-outs) goes through `TextService` filtering for broadcast.
- Rate limits: a global bucket per player (25/s, burst 40) plus one per action.

## Data model

See `src/server/Data/Template.luau`. Rules: string-keyed dictionaries only (DataStores
reject sparse arrays; QuestEngine stores progress under `"1"`, `"2"`... and a test enforces
it). New fields are added to the template and filled into old saves automatically.
"Earned" cash (`stats.earned`) is tracked separately from bought cash.

## Purchase flow

```
Phone ─(our confirm sheet: exact price + contents)→ Net "PromptPurchase"
Server: id configured? daily cash cap? already owned? → MarketplaceService:Prompt*
Roblox prompt → player confirms → ProcessReceipt(receipt)
  ReceiptProcessor: profile loaded? receipt already confirmed? → Granted
                    else grant once, record receipt, SAVE → Granted only if save confirmed
                    any failure → NotProcessedYet (Roblox retries; no double grant)
```

## Performance

- Measured on the simulated build: **3,706 parts**, 365 models, 144 point lights (plus
  ~72 seasonal decoration parts and 36 lights at runtime).
- `StreamingEnabled` (target radius 768), buildings are `Atomic` models, towers use
  `StreamingMesh` LOD, the Spire and Ferris wheel are `Persistent` landmarks.
- Anchored static world; small parts have shadows off; decorative parts are non-colliding.
- Animation (Ferris wheel, turntables, shards) runs on the client only.
- Ambient NPCs only move when players are near, and relocate near players instead of
  simulating empty streets.
- Interiors are generated only while their owner is in the server.
- Low-graphics setting reserved in the save for older phones.

## Testing strategy

| Layer | How | Where |
|---|---|---|
| Lint | Selene (minimal Roblox std) | `selene.toml`, `roblox_min.yml` |
| Compile | Every file through the Luau compiler | `tests/compile.luau` |
| Domain logic | Unit tests on the official Luau VM | `tests/specs/*.spec.luau` |
| Content | Every quest/NPC/location/job/vehicle reference resolves | `QuestContent.spec`, `Config.spec` |
| World | Real CityBuilder/VehicleFactory/InteriorBuilder against an engine mock | `WorldSmoke.spec` |
| Build | Rojo builds the place file | `rojo build` |
| End-to-end | Engine simulation: all services + real client UI, multiple players, fuzzing | `Integration.spec`, `Features.spec`, `tests/mock/Roblox.luau` |
| In-engine | **Not run** (no Studio here) — checklist in docs/RUNBOOK.md | — |
