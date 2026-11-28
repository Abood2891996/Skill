# DEVELOPMENT_ROADMAP — Halcyon

## Where we are (v0.1 "First Ferry" — this build)

P0 and P1 are built, most of P2 is built, and parts of P3 are started. **No in-engine
testing has been done yet** (this was built without Roblox Studio). The first milestone is
therefore *Studio verification*, not new features.

## Milestone 1 — Studio verification (owner, ~1–2 days)
Follow `docs/RUNBOOK.md` §First run checklist:
1. Sync with Rojo, press Play, read the Output window for errors.
2. Tune vehicle feel (`WheelDirection`, steering sign, torque) — physics can only be
   tuned in the engine.
3. Walk the Chapter 1 path end to end. Check NPCs stand on the ground and the waypoints line up.
4. Test on a phone (Studio device emulator + a real phone via Team Test).
5. Enable API Services, then test saving: rejoin and check your cash persists.
6. Create the passes/products on the Creator Dashboard and paste the ids into `Config/Products`.

## Milestone 2 — Polish (P1/P2 finish)
- Licensed audio: engines, horns, UI, ambience (slots in `Config/Sounds`).
- Replace the code-built pedestrians' default look with outfits (HumanoidDescription accessories).
- Mini-map / full map in the Phone with district prosperity heat.
- Taxi rider stories (branching tips), photo mode.
- Swap `SessionStore` for ProfileStore if preferred (contained change in `DataService`).
- Turn on `--!strict` type checking with luau-lsp in VS Code and fix the reports.

## Milestone 3 — Social season (P2)
- Crews (social clubs) with a shared clubhouse home and crew Open Houses.
- Weekly Block Party finals: districts compete on prosperity and the winner gets a city-wide party.
- Apprentice system (veterans mentor newcomers on co-op jobs).
- Gala invitations for Elite+ players.

## Milestone 4 — Live ops (P3)
- Seasonal map variants (Season of the Tide), seasonal titles and paints.
- Optional seasonal pass, only if retention data says players want more structure. It
  must be free-track-first, with no FOMO timers on Robux items.
- Chapter 6 "The Second Ledger" (Undercity expansion).
- Safe trading desk (after a security review; escrow + session lock).

## Update cadence (suggested)
- Weekly: rotate the event weights, tune economy from analytics, write fresh news headlines.
- Monthly: one new side-mission chain plus a new earnable paint or title.
- Quarterly: a district or chapter.

## Metrics to watch (AnalyticsService, already instrumented)
Onboarding funnel (joined → intro → met Marlo → first job → first vehicle → chapter 1),
economy sources/sinks by transaction type, level-ups, quest completions, passes
purchased, and products granted. Use them to remove friction, **not** to pressure spending.
