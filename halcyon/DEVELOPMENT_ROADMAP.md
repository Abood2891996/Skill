# DEVELOPMENT_ROADMAP — Halcyon

## Where we are: v0.2 "Second Ledger"

Everything that v0.1's roadmap listed for Milestones 2–4 that can be built without Roblox
Studio is now built and covered by the end-to-end simulation. That includes Chapter 6,
races, crews, trading, the District Cup, seasons, taxi riders, mentoring, Gala
invitations, the map and minimap, photo mode and the radio. See docs/FEATURES.md for the
exact list and what is still a placeholder.

## Milestone 1 — Studio verification (owner, first)
Follow `docs/RUNBOOK.md` §D. Everything has passed automated checks, but **nothing has run
inside Roblox yet**:
1. Sync with Rojo, Play, and read Output for errors.
2. Tune vehicle feel (`WheelDirection`, steering sign, torque) and check that race checkpoints sit on roads.
3. Play Chapter 1 on a phone (device emulator + Team Test).
4. Enable API Services and confirm saving, crews and the District Cup persist.
5. Create the passes/products/subscription and paste the ids into `Config/Products`.

## Milestone 2 — Content polish (needs Studio or assets)
- Licensed audio: engines, horns, UI, ambience, radio stations (`Config/Sounds`).
- Pedestrian clothing and accessories (HumanoidDescription asset ids).
- Turn on `--!strict` with luau-lsp in VS Code and fix the reports.
- Optional: swap SessionStore for ProfileStore (contained change in `DataService`).

## Milestone 3 — Next features (P3)
- Crew clubhouses (a shared crew home with crew Open Houses).
- Seasonal map variants (flooded docks in the Tide season, snow in winter).
- Photo contest on the news screens; free camera for photo mode.
- City Council weekly vote on the next week's events.
- Vintage car restoration chain at Rustbelt Garage.
- Chapter 7, after the Iris choice.
- Optional seasonal pass, **only if** analytics show players want more structure
  (free track first, no timers on Robux items).

## Update cadence (suggested)
- Weekly: tune event weights and economy from analytics, write fresh headlines; the Cup resets itself.
- Monthly: a new side-mission chain and a new earnable paint or title; Insider paints rotate on their own.
- Quarterly: a new chapter, district or race track (all data-driven).

## Metrics to watch (already instrumented)
Onboarding funnel, economy sources and sinks, level-ups, quest completions, passes,
products and trades. Use them to remove friction, never to pressure spending.
