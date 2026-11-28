# TEST_RESULTS — Halcyon v0.3

v0.3 adds 18 tests (161 total): enterable buildings (doorway gap, floor, furniture),
characters inside, free car stands, home buildings, labels, no empty fields, the road
network, and end-to-end tests of the welcome screen, NEXT banner, markers, CAR button,
free rentals, treats and the full-screen map. City: 7,601 parts, 159 lights.

A top-down render of the generated city (the dump comes from the simulation) is now
used to check the layout visually. It is how the "mostly empty grass" problem was found and fixed.

---


Run with `bash tests/check.sh` on 2026-11-28 in a Linux cloud container.

| Check | Tool | Result |
|---|---|---|
| Lint | Selene 0.31.0 (minimal Roblox std) | **0 errors, 0 warnings** |
| Compile | Official Luau compiler (Luau 0.663) over all 90 source files | **90 compiled, 0 errors** |
| Tests | 161 tests on the official Luau VM | **161 passed, 0 failed** |
| Place build | Rojo 7.7.1 | **Built `build/Halcyon.rbxl`** |

## Layers
1. **Unit tests (pure logic):** QuestEngine, JobEngine, RaceEngine, CrewEngine,
   TradeEngine, DistrictCup, Season, Wallet, Progression, SessionStore, ReceiptProcessor,
   utilities.
2. **Content tests:** every one of the 55 quests and every NPC, location, job, vehicle,
   race, season, title and paint reference resolves. The story is one unbroken chain from
   ch1 to ch6. Race medal times are physically possible and not trivially easy.
3. **World smoke:** the real CityBuilder, VehicleFactory and InteriorBuilder run against
   the engine simulation (3,706 parts, 144 lights).
4. **End-to-end simulation** (`tests/mock/Roblox.luau`): boots **all server services**,
   plays as up to 7 players, and runs the **real client UI** against the server, clicking
   its buttons. It covers:
   - Chapter 1 end to end, all 6 jobs, co-op, and teleport rejection.
   - Purchases: exactly-once receipts, save failures, passes, caps, filtered shout-outs.
   - Saving, rejoining, cross-server locks and shutdown.
   - **Every server action fuzzed** with garbage input.
   - Rate limits, the VIP lounge and Insider perks, taxi riders, mentoring, races (placings and
     disqualification), District Cup flush and rewards, seasons, crews (full lifecycle),
     trading (including the last-second-switch scam), Gala invitations, and Chapter 6 end
     to end.
   - The map, photo mode, radio and race HUD.
   - Any error in any coroutine, and any handler/render failure warning, fails the run.

## Real bugs these tests caught and that are now fixed
| Bug | Impact if shipped |
|---|---|
| Job arrival loop read a finished task | **Every job would stop working after the first completed task** (the loop thread dies) |
| Quest list sort didn't know "seasonal" | **No player would receive UI state** (StateService build crashed) |
| Quest progress keyed by numbers | Saves could be rejected by DataStores (sparse arrays) |
| Velvet Lounge door had no handler and the building was solid | A **paid** perk did nothing |
| Insider monthly paint never granted | A **paid** subscription perk missing |
| Crestview gold time beatable on the starter scooter; Bay Loop gold impossible | Broken race medals |
| Crew creation rate limit too tight | Players fixing a typo got "slow down" |
| Daily counters only reset on rejoin | The daily cash cap was wrong for long sessions |
| Rooftop location reserved a city block | Wasted block, location mismatch |
| Two argument-count mistakes, one use-before-declare | Client errors |

## Not tested here (requires Roblox Studio)
Physics and driving feel, rendering and lighting, real Roblox services (DataStore,
Marketplace, TextService, Analytics behave as documented, but are simulated here),
replication, streaming, mobile performance and real-device UI layout, NPC pathfinding.
The simulation is not Roblox. Use the checklist in `docs/RUNBOOK.md` §D.
